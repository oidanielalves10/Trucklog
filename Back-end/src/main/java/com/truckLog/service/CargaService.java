package com.truckLog.service;

import com.truckLog.dto.CargaDTO;
import com.truckLog.model.Caminhao;
import com.truckLog.model.Carga;
import com.truckLog.model.FilaEspera;
import com.truckLog.repository.CaminhaoRepository;
import com.truckLog.repository.CargaRepository;
import com.truckLog.repository.FilaEsperaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
public class CargaService {

    @Autowired
    private CargaRepository cargaRepository;

    @Autowired
    private CaminhaoRepository caminhaoRepository;

    @Autowired
    private FilaEsperaRepository filaEsperaRepository;

    public Optional<Carga> buscarPorCaminhaoId(Long caminhaoId) {
        return cargaRepository.findByCaminhaoId(caminhaoId);
    }

    /**
     * Salva uma carga associada a um caminhão e define horário de liberação
     * com base no maior ID atual da tabela FilaEspera, mesmo que a fila esteja vazia.
     */
    @Transactional
    public ResponseEntity<CargaDTO> save(CargaDTO dto) {
        Caminhao caminhao = caminhaoRepository.findById(dto.caminhaoId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Caminhão não encontrado"));

        if (caminhao.getCarga() != null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Este caminhão já possui uma carga");
        }

        Carga carga = new Carga(dto, caminhao);
        Carga cargaSalva = cargaRepository.save(carga);

        // Define o tempo de liberação com base no maior ID da fila
        long maiorId = filaEsperaRepository.findTopByOrderByIdDesc()
                .map(FilaEspera::getId)
                .orElse(0L);

        long segundosAdicionais = 180 + maiorId * 30;

        caminhao.setHorarioLiberacao(LocalDateTime.now().plusSeconds(segundosAdicionais));
        caminhaoRepository.save(caminhao);

        return ResponseEntity.ok(CargaDTO.fromEntity(cargaSalva));
    }

    public ResponseEntity<List<CargaDTO>> listarTodas() {
        List<CargaDTO> lista = cargaRepository.findAll()
                .stream()
                .map(CargaDTO::fromEntity)
                .toList();
        return ResponseEntity.ok(lista);
    }

    @Transactional
    public void deletarPorPlaca(String placa) {
        Caminhao caminhao = caminhaoRepository.findByPlaca(placa)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Caminhão não encontrado"));

        cargaRepository.findByCaminhaoId(caminhao.getId())
                .ifPresent(cargaRepository::delete);
    }
}
