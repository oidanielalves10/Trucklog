package com.truckLog.dto;

import com.truckLog.model.FilaEspera;

import java.time.LocalDateTime;
import java.util.List;

public record FilaEsperaDTO(
        Long id,
        Long motoristaId,
        LocalDateTime horaEntrada,
        LocalDateTime horarioLiberacao, // ⬅️ NOVO CAMPO
        boolean emAtendimento
) {

    public static FilaEsperaDTO fromEntity(FilaEspera filaEspera) {
        return new FilaEsperaDTO(
                filaEspera.getId(),
                filaEspera.getMotorista().getId(),
                filaEspera.getHoraEntrada(),
                filaEspera.getHorarioLiberacao(), // ⬅️ PEGANDO DO MODEL
                filaEspera.isEmAtendimento()
        );
    }

    public static List<FilaEsperaDTO> listDTO(List<FilaEspera> filaEspera){
        return filaEspera.stream().map(FilaEsperaDTO::fromEntity).toList();
    }
}
