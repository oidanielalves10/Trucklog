    package com.truckLog.repository;

    import com.truckLog.model.FilaEspera;
    import org.springframework.data.jpa.repository.JpaRepository;

    import java.time.LocalDateTime;
    import java.util.List;
    import java.util.Optional;

    public interface FilaEsperaRepository extends JpaRepository<FilaEspera, Long> {

        // Lista todos os registros ordenados pela hora de entrada (primeiro quem chegou)
        List<FilaEspera> findAllByOrderByHoraEntradaAsc();

        // Busca a fila associada a um motorista específico
        Optional<FilaEspera> findByMotoristaId(Long motoristaId);

        // Deleta diretamente a fila de um motorista sem precisar buscar o objeto antes
        void deleteByMotoristaId(Long motoristaId);

        // Retorna o último registro inserido (com maior ID)
        Optional<FilaEspera> findTopByOrderByIdDesc();
    }

