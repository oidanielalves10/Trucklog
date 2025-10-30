package com.truckLog.service;

import com.truckLog.dto.CaminhaoDTO;
import com.truckLog.model.Caminhao;
import com.truckLog.model.Motorista;
import com.truckLog.repository.CaminhaoRepository;
import com.truckLog.repository.CargaRepository;
import com.truckLog.repository.FilaEsperaRepository;
import com.truckLog.repository.MotoristaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class CaminhaoService {

    @Autowired
    private CaminhaoRepository caminhaoRepository;

    @Autowired
    private MotoristaRepository motoristaRepository;

    @Autowired
    @Lazy
    private FilaEsperaService filaEsperaService;

    @Autowired
    private FilaEsperaRepository filaEsperaRepository;

    @Autowired
    private CargaRepository cargaRepository;

    // ================== 1) Cadastrar caminhão ==================
    @Transactional
    public ResponseEntity<CaminhaoDTO> save(CaminhaoDTO dto) {
        Motorista motorista = motoristaRepository
                .findByCpf(dto.motoristaCpf())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.BAD_REQUEST,
                        "Motorista inexistente: " + dto.motoristaCpf()
                ));

        caminhaoRepository.findByMotoristaId(motorista.getId())
                .ifPresent(this::deletarFluxoCompleto);

        Caminhao cam = new Caminhao(dto, motorista);
        cam.setHoraEntrada(LocalDateTime.now());
        Caminhao salvo = caminhaoRepository.save(cam);

        filaEsperaService.entrarNaFila(motorista.getId());

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(CaminhaoDTO.fromEntity(salvo));
    }

    // ================== 2) Liberação completa por caminhão ==================
    @Transactional
    public void liberarFluxoPorCaminhaoId(Long caminhaoId) {
        Caminhao cam = caminhaoRepository.findById(caminhaoId)
                .orElseThrow(() -> new RuntimeException("Caminhão não encontrado: " + caminhaoId));

        Long motoristaId = (cam.getMotorista() != null) ? cam.getMotorista().getId() : null;

        // Remove da fila
        if (motoristaId != null) {
            try {
                filaEsperaRepository.deleteByMotoristaId(motoristaId);
            } catch (Exception ignore) {}
        }

        // Deleta cargas vinculadas
        try {
            cargaRepository.deleteByCaminhaoId(caminhaoId);
        } catch (Exception ignore) {}

        // Remove vínculo do motorista
        try {
            Motorista m = cam.getMotorista();
            if (m != null) {
                m.setCaminhao(null);
                motoristaRepository.save(m);
            }
        } catch (Exception ignore) {}

        // Deleta caminhão
        if (caminhaoRepository.existsById(caminhaoId)) {
            caminhaoRepository.deleteById(caminhaoId);
        }
    }

    // ================== 3) Compatibilidade com métodos antigos ==================
    @Transactional
    public void liberarCaminhao(Long caminhaoId) {
        liberarFluxoPorCaminhaoId(caminhaoId);
    }

    @Transactional
    public void deletarFluxoCompleto(Caminhao cam) {
        liberarFluxoPorCaminhaoId(cam.getId());
    }

    // ================== 4) Deletar por placa ==================
    @Transactional
    public void deletarPorPlaca(String placa) {
        Caminhao cam = caminhaoRepository.findByPlaca(placa)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Caminhão não encontrado: " + placa
                ));
        deletarFluxoCompleto(cam);
    }

    // ================== 5) Listar todos ==================
    public List<CaminhaoDTO> findAll() {
        return caminhaoRepository.findAllByOrderByIdAsc().stream()
                .map(CaminhaoDTO::fromEntity)
                .collect(Collectors.toList());
    }

    // ================== 6) Listar caminhões sem carga ==================
    public List<CaminhaoDTO> findCaminhoesSemCarga() {
        return caminhaoRepository.findByCargaIsNull().stream()
                .map(CaminhaoDTO::fromEntity)
                .collect(Collectors.toList());
    }

    // ================== 7) Buscar por placa ==================
    public ResponseEntity<CaminhaoDTO> buscarPorPlaca(String placa) {
        return caminhaoRepository.findByPlaca(placa)
                .map(c -> ResponseEntity.ok(CaminhaoDTO.fromEntity(c)))
                .orElse(ResponseEntity.notFound().build());
    }

    // ================== 8) Buscar por motorista ==================
    public Optional<Caminhao> buscarPorMotoristaId(Long motoristaId) {
        return caminhaoRepository.findByMotoristaId(motoristaId);
    }

    // ================== 9) Atualizar horário de liberação ==================
    @Transactional
    public void atualizarHorarioLiberacao(Long id, LocalDateTime novoHorario) {
        Caminhao cam = caminhaoRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Caminhão não encontrado: " + id
                ));
        cam.setHorarioLiberacao(novoHorario);
        caminhaoRepository.save(cam);
    }

    // ================== 10) Listar fila com limpeza ==================
    @Transactional
    public List<CaminhaoDTO> findComCargaELiberacao() {
        LocalDateTime agora = LocalDateTime.now();

        caminhaoRepository.findByHorarioLiberacaoBefore(agora)
                .forEach(this::deletarFluxoCompleto);

        return caminhaoRepository.findAll().stream()
                .filter(c -> c.getCarga() != null && c.getHorarioLiberacao() != null)
                .map(CaminhaoDTO::fromEntity)
                .collect(Collectors.toList());
    }
}
