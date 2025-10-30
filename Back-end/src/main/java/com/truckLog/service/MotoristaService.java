package com.truckLog.service;

import com.truckLog.dto.MotoristaDTO;
import com.truckLog.model.Motorista;
import com.truckLog.repository.MotoristaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class MotoristaService {

    @Autowired
    private MotoristaRepository motoristaRepository;

    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    public ResponseEntity<MotoristaDTO> save(MotoristaDTO dto) {
        Motorista motorista = dto.toEntity(); // usa método do DTO

        // Criptografa a senha
        motorista.setSenha(passwordEncoder.encode(dto.senha()));

        Motorista salvo = motoristaRepository.save(motorista);

        return ResponseEntity.status(201).body(MotoristaDTO.fromEntity(salvo));
    }

    public ResponseEntity<List<MotoristaDTO>> findAll() {
        List<Motorista> motoristas = motoristaRepository.findAll();
        return ResponseEntity.ok(MotoristaDTO.listDTO(motoristas));
    }
}
