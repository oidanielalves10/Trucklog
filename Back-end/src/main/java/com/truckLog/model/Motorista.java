package com.truckLog.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.truckLog.dto.MotoristaDTO;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter
@Setter
public class Motorista {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nome;
    private String cpf;
    private String telefone;
    private String email;
    private String senha;

    @JsonIgnore
    @OneToOne(mappedBy = "motorista", cascade = CascadeType.ALL, orphanRemoval = true)
    private Caminhao caminhao;

    public Motorista() {}

    public Motorista(MotoristaDTO dto) {
        this.nome = dto.nome();
        this.cpf = dto.cpf();
        this.telefone = dto.telefone();
        this.email = dto.email();
        this.senha = dto.senha();
    }
}
