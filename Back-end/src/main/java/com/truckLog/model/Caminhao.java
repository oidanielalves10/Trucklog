package com.truckLog.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.truckLog.dto.CaminhaoDTO;
import com.truckLog.enums.TipoReboque;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Getter
@Setter
public class Caminhao {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String placa;
    private String modelo;

    @Enumerated(EnumType.STRING)
    private TipoReboque tipoReboque;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private LocalDateTime horarioLiberacao; // ← aqui o backend define now()+1min

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private LocalDateTime horaEntrada;

    @OneToOne
    @JsonIgnore
    @JoinColumn(name = "motorista_id", unique = true)
    private Motorista motorista;

    @OneToOne(mappedBy = "caminhao", cascade = CascadeType.ALL, orphanRemoval = true)
    private Carga carga;

    public Caminhao() {}

    // Construtor usado ao salvar; horário de liberação é sobrescrito no service
    public Caminhao(CaminhaoDTO dto, Motorista motorista) {
        this.placa = dto.placa();
        this.modelo = dto.modelo();
        this.motorista = motorista;
        this.tipoReboque = dto.tipoReboque();
        this.horarioLiberacao = dto.horarioLiberacao();
    }
}
