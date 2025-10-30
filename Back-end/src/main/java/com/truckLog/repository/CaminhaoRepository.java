// src/main/java/com/truckLog/repository/CaminhaoRepository.java
package com.truckLog.repository;

import com.truckLog.model.Caminhao;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface CaminhaoRepository extends JpaRepository<Caminhao, Long> {

    /** Busca caminhão pela placa. */
    Optional<Caminhao> findByPlaca(String placa);

    /** Busca caminhão pelo ID do motorista. */
    Optional<Caminhao> findByMotoristaId(Long motoristaId);

    /** Lista caminhões sem carga. */
    List<Caminhao> findByCargaIsNull();

    /** Lista todos em ordem de ID ascendente. */
    List<Caminhao> findAllByOrderByIdAsc();

    /**
     * Retorna todos os caminhões cujo horário de liberação já passou.
     * Usado para processar e remover expirados.
     */
    List<Caminhao> findByHorarioLiberacaoBefore(LocalDateTime agora);
}
