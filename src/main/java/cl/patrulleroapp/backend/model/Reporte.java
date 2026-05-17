package cl.patrulleroapp.backend.model;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@Entity
@Table(name = "reportes")
public class Reporte {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_reporte")
    private Integer idReporte;

    @Column(name = "fecha_generacion", nullable = false)
    private LocalDateTime fechaGeneracion;

    @Column(name = "url_archivo", nullable = false, length = 500)
    private String urlArchivo;

    // Tipo de reporte: "consolidado_turno" o "solicitud_individual"
    @Column(name = "tipo_reporte", length = 30)
    private String tipoReporte;

    // Relación 1:N — un turno puede generar múltiples reportes
    // (reporte consolidado al cierre + reportes individuales por solicitud)
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "id_turno", nullable = false)
    private Turno turno;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "id_supervisor", nullable = false)
    private Usuario supervisor;
}
