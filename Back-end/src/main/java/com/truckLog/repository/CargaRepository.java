package com.truckLog.repository;

import com.truckLog.model.Carga;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface CargaRepository extends JpaRepository<Carga, Long> {

    // Delete em massa por FK, forçando flush/clear do contexto
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("DELETE FROM Carga c WHERE c.caminhao.id = :caminhaoId")
    void deleteByCaminhaoId(@Param("caminhaoId") Long caminhaoId);

    // Se a relação for OneToOne (carga ativa por caminhão)
    Optional<Carga> findByCaminhaoId(Long caminhaoId);

    boolean existsByCaminhaoId(Long caminhaoId);
}
