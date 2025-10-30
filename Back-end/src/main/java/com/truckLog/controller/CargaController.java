package com.truckLog.controller;

import com.truckLog.dto.CargaDTO;
import com.truckLog.service.CargaService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/carga")
public class CargaController {

    @Autowired
    private CargaService cargaService;

    @PostMapping
    public ResponseEntity<CargaDTO> save(@RequestBody CargaDTO cargaDTO) {
        return cargaService.save(cargaDTO);
    }

    @GetMapping
    public ResponseEntity<List<CargaDTO>> listarTodas() {
        return cargaService.listarTodas();
    }

    @DeleteMapping("/por-placa/{placa}")
    public ResponseEntity<Void> deletarPorPlaca(@PathVariable String placa) {
        cargaService.deletarPorPlaca(placa);
        return ResponseEntity.noContent().build();
    }
}
