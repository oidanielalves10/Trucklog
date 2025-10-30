package com.truckLog.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.truckLog.dto.CargaDTO;
import com.truckLog.enums.TipoCarga;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter
@Setter
public class Carga {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String descricao;

    private Double peso;

    @Enumerated(EnumType.STRING)
    private TipoCarga tipoCarga;

    @OneToOne
    @JoinColumn(name = "caminhao_id", unique = true)
    @JsonIgnore
    private Caminhao caminhao;

    public Carga() {}

    public Carga(CargaDTO dto, Caminhao caminhao) {
        this.descricao = dto.descricao();
        this.peso = dto.peso();
        this.tipoCarga = dto.tipoCarga();
        this.caminhao = caminhao;
    }


}
