package com.truckLog.dto;

public record FilaEsperaDetalhadaDTO(
        String nomeMotorista,
        String placaVeiculo,
        String tipoCarga,
        String horaEntrada,
        boolean emAtendimento,
        int posicaoNaFila,
        String horarioLiberacao
) {}
