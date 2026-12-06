package com.impactoti.repository;

import com.impactoti.model.HistorialIncidencia;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface HistorialIncidenciaRepository extends JpaRepository<HistorialIncidencia, Long> {

    List<HistorialIncidencia> findByIncidenciaIdOrderByFechaEventoDesc(Long incidenciaId);
}
