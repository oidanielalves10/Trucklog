package com.truckLog.dto;

import com.truckLog.model.Motorista;
import com.truckLog.repository.MotoristaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Optional;

public record LoginDTO(
        String cpf,
        String senha
) {
}
