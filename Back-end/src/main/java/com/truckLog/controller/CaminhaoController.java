package com.truckLog.controller;

import com.truckLog.dto.CaminhaoDTO;
import com.truckLog.service.CaminhaoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/caminhao")
public class CaminhaoController {

    @Autowired
    private CaminhaoService caminhaoService;

    @PostMapping
    public ResponseEntity<CaminhaoDTO> save(@RequestBody CaminhaoDTO dto) {
        return caminhaoService.save(dto);
    }

    @GetMapping
    public ResponseEntity<List<CaminhaoDTO>> listarTodos() {
        return ResponseEntity.ok(caminhaoService.findAll());
    }

    @GetMapping("/placa/{placa}")
    public ResponseEntity<CaminhaoDTO> buscarPorPlaca(@PathVariable String placa) {
        return caminhaoService.buscarPorPlaca(placa);
    }

    @GetMapping("/sem-carga")
    public ResponseEntity<List<CaminhaoDTO>> listarSemCarga() {
        return ResponseEntity.ok(caminhaoService.findCaminhoesSemCarga());
    }

    @GetMapping("/fila")
    public ResponseEntity<List<CaminhaoDTO>> listarFila() {
        return ResponseEntity.ok(caminhaoService.findComCargaELiberacao());
    }

    @PutMapping("/{id}/atualizar-liberacao")
    public ResponseEntity<Void> atualizarHorarioLiberacao(
            @PathVariable Long id,
            @RequestParam String horario
    ) {
        LocalDateTime novo = LocalDateTime.parse(horario);
        caminhaoService.atualizarHorarioLiberacao(id, novo);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/{placa}")
    public ResponseEntity<Void> deletarPorPlaca(@PathVariable String placa) {
        caminhaoService.deletarPorPlaca(placa);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/liberar/{caminhaoId}")
    public ResponseEntity<?> liberar(@PathVariable Long caminhaoId) {
        try {
            caminhaoService.liberarFluxoPorCaminhaoId(caminhaoId);
            return ResponseEntity.ok("Veículo liberado com sucesso.");
        } catch (RuntimeException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body("Não foi possível liberar: " + ex.getMessage());
        } catch (Exception ex) {
            ex.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Falha ao liberar veículo " + caminhaoId + ": " + ex.getMessage());
        }
    }
}
