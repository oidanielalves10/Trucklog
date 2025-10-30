package com.truckLog.controller;

import com.truckLog.dto.LoginDTO;
import com.truckLog.model.Motorista;
import com.truckLog.repository.MotoristaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Optional;

@RestController
@RequestMapping("/login")
@CrossOrigin(origins = "*")
public class AuthController {

    @Autowired
    private MotoristaRepository motoristaRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @PostMapping
    public ResponseEntity<?> login(@RequestBody LoginDTO loginDTO) {
        String cpf = loginDTO.cpf().replaceAll("\\D", "");
        String senha = loginDTO.senha();

        Optional<Motorista> motoristaOpt = motoristaRepository.findByCpf(cpf);

        if (motoristaOpt.isEmpty()) {
            return ResponseEntity.status(404).body("Motorista não encontrado");
        }

        Motorista motorista = motoristaOpt.get();

        if (passwordEncoder.matches(senha, motorista.getSenha())) {
            return ResponseEntity.ok(motorista);
        } else {
            return ResponseEntity.status(401).body("Senha incorreta");
        }
    }
}
