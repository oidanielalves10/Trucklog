package com.truckLog.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.truckLog.dto.FilaEsperaDTO;
import com.truckLog.model.Motorista;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
@Entity
public class FilaEspera {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.EAGER)
    private Motorista motorista;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime horaEntrada;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime horarioLiberacao; // ⬅️ NOVO CAMPO AQUI

    private boolean emAtendimento;

    public FilaEspera() {}

    public FilaEspera(FilaEsperaDTO filaEsperaDTO, Motorista motorista){
        this.motorista = motorista;
        this.horaEntrada = LocalDateTime.now();
        this.emAtendimento = false;
    }

    public FilaEspera(Motorista motorista) {
        this.motorista = motorista;
        this.horaEntrada = LocalDateTime.now();
        this.emAtendimento = false;
    }
}
