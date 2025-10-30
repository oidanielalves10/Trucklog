package com.truckLog.controller;

import com.truckLog.dto.FilaEsperaDTO;
import com.truckLog.dto.FilaEsperaDetalhadaDTO;
import com.truckLog.model.Caminhao;
import com.truckLog.model.Carga;
import com.truckLog.model.FilaEspera;
import com.truckLog.model.Motorista;
import com.truckLog.service.CaminhaoService;
import com.truckLog.service.CargaService;
import com.truckLog.service.FilaEsperaService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/fila-espera")
@CrossOrigin(origins = "*")
public class FilaEsperaController {

    @Autowired
    private FilaEsperaService filaEsperaService;

    @Autowired
    private CaminhaoService caminhaoService;

    @Autowired
    private CargaService cargaService;

    @PostMapping("/entrar/{motoristaId}")
    public ResponseEntity<FilaEsperaDTO> entrarNaFila(@PathVariable Long motoristaId) {
        FilaEspera f = filaEsperaService.entrarNaFila(motoristaId);
        return ResponseEntity.ok(FilaEsperaDTO.fromEntity(f));
    }

    @DeleteMapping("/sair/{motoristaId}")
    public ResponseEntity<Void> sairDaFila(@PathVariable Long motoristaId) {
        filaEsperaService.sairDaFila(motoristaId);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/lista")
    public ResponseEntity<List<FilaEsperaDTO>> listarFila() {
        var lista = filaEsperaService.listarFila();
        return ResponseEntity.ok(FilaEsperaDTO.listDTO(lista));
    }

    @GetMapping("/posicao/{motoristaId}")
    public ResponseEntity<Integer> posicaoNaFila(@PathVariable Long motoristaId) {
        return ResponseEntity.ok(filaEsperaService.posicaoNaFila(motoristaId));
    }

    @GetMapping("/detalhado/{motoristaId}")
    public ResponseEntity<?> buscarInfoDetalhada(@PathVariable Long motoristaId) {
        try {
            FilaEspera f = filaEsperaService.buscarPorMotoristaId(motoristaId);
            Motorista m = f.getMotorista();

            var camOpt = caminhaoService.buscarPorMotoristaId(motoristaId);
            if (camOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Caminhão não encontrado.");
            }
            Caminhao cam = camOpt.get();

            var cargOpt = cargaService.buscarPorCaminhaoId(cam.getId());
            if (cargOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Carga não encontrada.");
            }
            Carga carga = cargOpt.get();

            var dto = new FilaEsperaDetalhadaDTO(
                    m.getNome(),
                    cam.getPlaca(),
                    carga.getTipoCarga().toString(),
                    f.getHoraEntrada() != null ? f.getHoraEntrada().toString() : null,
                    f.isEmAtendimento(),
                    filaEsperaService.posicaoNaFila(motoristaId),
                    f.getHorarioLiberacao() != null ? f.getHorarioLiberacao().toString() : null
            );
            return ResponseEntity.ok(dto);

        } catch (RuntimeException ex) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(ex.getMessage());
        }
    }

    @GetMapping("/detalhado/cpf/{cpf}")
    public ResponseEntity<Object> buscarInfoDetalhadaPorCpf(@PathVariable String cpf) {
        return filaEsperaService.buscarInfoDetalhadaPorCpf(cpf)
                .<ResponseEntity<Object>>map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body("Nenhum agendamento encontrado para o CPF: " + cpf));
    }

    @GetMapping("/processar")
    public ResponseEntity<String> processarLiberacoes() {
        filaEsperaService.listarFila();
        return ResponseEntity.ok("Fila processada com sucesso.");
    }
}
