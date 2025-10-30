package com.truckLog.dto;

import com.truckLog.model.Motorista;

import java.util.List;

public record MotoristaDTO(
        Long id,
        String nome,
        String cpf,
        String telefone,
        String email,
        String senha
) {
    // Constrói um DTO a partir de uma entidade Motorista
    public static MotoristaDTO fromEntity(Motorista motorista) {
        return new MotoristaDTO(
                motorista.getId(),
                motorista.getNome(),
                motorista.getCpf(),
                motorista.getTelefone(),
                motorista.getEmail(),
                motorista.getSenha()
        );
    }

    // Constrói uma lista de DTOs a partir de uma lista de entidades
    public static List<MotoristaDTO> listDTO(List<Motorista> motoristas) {
        return motoristas.stream().map(MotoristaDTO::fromEntity).toList();
    }

    // Constrói uma entidade a partir de um DTO
    public Motorista toEntity() {
        Motorista motorista = new Motorista();
        motorista.setId(this.id); // Pode ser nulo no momento de criação
        motorista.setNome(this.nome);
        motorista.setCpf(this.cpf);
        motorista.setTelefone(this.telefone);
        motorista.setEmail(this.email);
        motorista.setSenha(this.senha);
        return motorista;
    }
}
