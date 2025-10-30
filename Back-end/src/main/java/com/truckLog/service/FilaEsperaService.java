package com.truckLog.service;

import com.truckLog.dto.FilaEsperaDetalhadaDTO;
import com.truckLog.model.Caminhao;
import com.truckLog.model.Carga;
import com.truckLog.model.FilaEspera;
import com.truckLog.model.Motorista;
import com.truckLog.repository.CargaRepository;
import com.truckLog.repository.FilaEsperaRepository;
import com.truckLog.repository.MotoristaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;

@Service
public class FilaEsperaService {

    @Autowired private FilaEsperaRepository filaEsperaRepository;
    @Autowired private MotoristaRepository motoristaRepository;
    @Autowired @Lazy private CaminhaoService caminhaoService;
    @Autowired private CargaRepository cargaRepository;

    private static final int BASE_SEGUNDOS = 120;
    private static final int INCR_SEGUNDOS = 10;
    private static final DateTimeFormatter ISO = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    @Transactional
    protected void limparExpirados() {
        List<FilaEspera> todos = filaEsperaRepository.findAll();
        LocalDateTime agora = LocalDateTime.now();
        boolean removeu = false;

        for (FilaEspera f : todos) {
            try {
                if (f.getHorarioLiberacao() != null && !f.getHorarioLiberacao().isAfter(agora)) {
                    Long motoristaId = f.getMotorista() != null ? f.getMotorista().getId() : null;

                    if (motoristaId != null) {
                        filaEsperaRepository.deleteByMotoristaId(motoristaId);
                    } else {
                        filaEsperaRepository.delete(f);
                    }
                    removeu = true;

                    if (motoristaId != null) {
                        caminhaoService.buscarPorMotoristaId(motoristaId).ifPresent(cam -> {
                            try {
                                caminhaoService.liberarFluxoPorCaminhaoId(cam.getId());
                            } catch (Exception e) {
                                System.err.println("[limparExpirados] Falha ao liberar caminhão ID " + cam.getId() + ": " + e.getMessage());
                            }
                        });
                    }
                }
            } catch (Exception e) {
                System.err.println("[limparExpirados] Erro ao processar fila ID " + f.getId() + ": " + e.getMessage());
            }
        }

        if (removeu) {
            reordenarFila();
        }
    }

    private LocalDateTime calcularHorarioLiberacao(long posicaoAtual) {
        return LocalDateTime.now().plusSeconds(BASE_SEGUNDOS + (INCR_SEGUNDOS * posicaoAtual));
    }

    @Transactional
    public FilaEspera entrarNaFila(Long motoristaId) {
        Motorista m = motoristaRepository.findById(motoristaId)
                .orElseThrow(() -> new RuntimeException("Motorista não encontrado: " + motoristaId));

        if (filaEsperaRepository.findByMotoristaId(motoristaId).isPresent()) {
            throw new RuntimeException("Motorista já está na fila");
        }

        limparExpirados();

        List<FilaEspera> ativos = filaEsperaRepository.findAllByOrderByHoraEntradaAsc();
        long posicao = ativos.size();

        LocalDateTime horarioLiberacao = calcularHorarioLiberacao(posicao);
        LocalDateTime agora = LocalDateTime.now();
        long delta = java.time.Duration.between(agora, horarioLiberacao).getSeconds();

        System.out.printf("[FILA] Novo motorista ID=%d | posição=%d | tempo=%ds%n",
                motoristaId, posicao + 1, delta);

        FilaEspera f = new FilaEspera(m);
        f.setHorarioLiberacao(horarioLiberacao);
        return filaEsperaRepository.save(f);
    }

    @Transactional
    public void sairDaFila(Long motoristaId) {
        filaEsperaRepository.deleteByMotoristaId(motoristaId);
        reordenarFila();

        caminhaoService.buscarPorMotoristaId(motoristaId).ifPresent(cam -> {
            try {
                caminhaoService.liberarFluxoPorCaminhaoId(cam.getId());
            } catch (Exception e) {
                System.err.println("[sairDaFila] Falha ao liberar caminhão ID " + cam.getId() + ": " + e.getMessage());
            }
        });
    }

    private void reordenarFila() {
        List<FilaEspera> fila = filaEsperaRepository.findAllByOrderByHoraEntradaAsc();
        LocalDateTime agora = LocalDateTime.now();

        for (int i = 0; i < fila.size(); i++) {
            FilaEspera f = fila.get(i);
            LocalDateTime novoHorario = agora.plusSeconds(BASE_SEGUNDOS + (INCR_SEGUNDOS * i));
            f.setHorarioLiberacao(novoHorario);
            filaEsperaRepository.save(f);
        }

        System.out.println("[Fila] Reordenada automaticamente. Total ativo: " + fila.size());
    }

    @Transactional(readOnly = true)
    public List<FilaEspera> listarFila() {
        limparExpirados();
        return filaEsperaRepository.findAllByOrderByHoraEntradaAsc();
    }

    @Transactional(readOnly = true)
    public int posicaoNaFila(Long motoristaId) {
        List<FilaEspera> lista = filaEsperaRepository.findAllByOrderByHoraEntradaAsc();
        for (int i = 0; i < lista.size(); i++) {
            if (lista.get(i).getMotorista().getId().equals(motoristaId)) {
                return i + 1;
            }
        }
        return -1;
    }

    @Transactional(readOnly = true)
    public FilaEspera buscarPorMotoristaId(Long motoristaId) {
        return filaEsperaRepository.findByMotoristaId(motoristaId)
                .orElseThrow(() -> new RuntimeException("Motorista não está na fila: " + motoristaId));
    }

    @Transactional(readOnly = true)
    public Optional<FilaEsperaDetalhadaDTO> buscarInfoDetalhadaPorCpf(String cpf) {
        limparExpirados();

        return motoristaRepository.findByCpf(cpf).flatMap(motorista -> {
            Optional<FilaEspera> filaOpt = filaEsperaRepository.findByMotoristaId(motorista.getId());
            if (filaOpt.isEmpty()) return Optional.empty();

            FilaEspera f = filaOpt.get();
            Optional<Caminhao> camOpt = caminhaoService.buscarPorMotoristaId(motorista.getId());
            if (camOpt.isEmpty()) return Optional.empty();

            Optional<Carga> cargaOpt = cargaRepository.findByCaminhaoId(camOpt.get().getId());
            if (cargaOpt.isEmpty()) return Optional.empty();

            Caminhao cam = camOpt.get();
            Carga carga = cargaOpt.get();
            int pos = posicaoNaFila(motorista.getId());

            FilaEsperaDetalhadaDTO dto = new FilaEsperaDetalhadaDTO(
                    motorista.getNome(),
                    cam.getPlaca(),
                    String.valueOf(carga.getTipoCarga()),
                    f.getHoraEntrada() != null ? f.getHoraEntrada().format(ISO) : null,
                    f.isEmAtendimento(),
                    pos,
                    f.getHorarioLiberacao() != null ? f.getHorarioLiberacao().format(ISO) : null
            );
            return Optional.of(dto);
        });
    }
}
