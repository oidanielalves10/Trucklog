package com.truckLog.controller;

import com.truckLog.dto.MotoristaDTO;
import com.truckLog.service.MotoristaService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/motorista")
public class MotoristaController {

    @Autowired
    private MotoristaService motoristaService;

    @PostMapping
    public ResponseEntity<?> save(@RequestBody MotoristaDTO dto) {
        try {
            return ResponseEntity.status(201).body(motoristaService.save(dto));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body("Erro ao cadastrar motorista: " + e.getMessage());
        }
    }

    @GetMapping
    public ResponseEntity<List<MotoristaDTO>> findAll() {
        return motoristaService.findAll();
    }
}
