package com.truckLog.dto;

import com.truckLog.enums.TipoReboque;
import com.truckLog.model.Caminhao;

import java.time.LocalDateTime;

public record CaminhaoDTO(
        Long id,
        String placa,
        String modelo,
        TipoReboque tipoReboque,
        String motoristaCpf,
        LocalDateTime horarioLiberacao
) {
    public static CaminhaoDTO fromEntity(Caminhao caminhao) {
        return new CaminhaoDTO(
                caminhao.getId(),
                caminhao.getPlaca(),
                caminhao.getModelo(),
                caminhao.getTipoReboque(),
                caminhao.getMotorista().getCpf(),
                caminhao.getHorarioLiberacao()
        );
    }
}
