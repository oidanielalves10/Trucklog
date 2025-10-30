package com.truckLog.dto;

import com.truckLog.enums.TipoCarga;
import com.truckLog.model.Carga;

public record CargaDTO(
        Long id,
        String descricao,
        double peso,
        TipoCarga tipoCarga,
        Long caminhaoId
) {
    public static CargaDTO fromEntity(Carga carga) {
        return new CargaDTO(
                carga.getId(),
                carga.getDescricao(),
                carga.getPeso(),
                carga.getTipoCarga(),
                carga.getCaminhao() != null ? carga.getCaminhao().getId() : null
        );
    }
}
