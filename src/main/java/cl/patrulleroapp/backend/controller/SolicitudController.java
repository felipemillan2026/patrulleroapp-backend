package cl.patrulleroapp.backend.controller;

import cl.patrulleroapp.backend.dto.SolicitudRequest;
import cl.patrulleroapp.backend.dto.SolicitudResponse;
import cl.patrulleroapp.backend.service.ReporteService;
import cl.patrulleroapp.backend.service.SolicitudService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/solicitudes")
@RequiredArgsConstructor
public class SolicitudController {

    private final SolicitudService solicitudService;
    private final ReporteService reporteService;

    @PostMapping
    public ResponseEntity<?> crearSolicitud(@RequestBody SolicitudRequest request) {
        try {
            SolicitudResponse response = solicitudService.crearSolicitud(request);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @GetMapping("/mis-solicitudes")
    public ResponseEntity<List<SolicitudResponse>> getMisSolicitudes() {
        return ResponseEntity.ok(solicitudService.getMisSolicitudes());
    }

    @GetMapping("/turno-activo")
    public ResponseEntity<?> getSolicitudesTurnoActivo() {
        try {
            return ResponseEntity.ok(solicitudService.getSolicitudesTurnoActivo());
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(e.getMessage());
        }
    }

    @GetMapping("/turno/{idTurno}")
    public ResponseEntity<?> getSolicitudesPorTurno(@PathVariable Integer idTurno) {
        try {
            return ResponseEntity.ok(solicitudService.getSolicitudesPorTurno(idTurno));
        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(e.getMessage());
        }
    }

    @PutMapping("/{id}/estado")
    public ResponseEntity<?> actualizarEstado(
            @PathVariable Integer id,
            @RequestParam String estado) {
        try {
            return ResponseEntity.ok(solicitudService.actualizarEstado(id, estado));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/{id}/centralista")
    public ResponseEntity<?> editarSolicitudCentralista(
            @PathVariable Integer id,
            @RequestBody SolicitudRequest request) {
        try {
            return ResponseEntity.ok(solicitudService.editarSolicitudCentralista(id, request));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> editarSolicitud(
            @PathVariable Integer id,
            @RequestBody SolicitudRequest request) {
        try {
            return ResponseEntity.ok(solicitudService.editarSolicitud(id, request));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }

    /**
     * Descarga el PDF individual de una solicitud específica.
     * Genera el reporte on-the-fly con iText y persiste registro
     * en la tabla reportes asociado al turno (cardinalidad 1:N).
     */
    @GetMapping("/{id}/reporte")
    public ResponseEntity<?> descargarReporteSolicitud(@PathVariable Integer id) {
        try {
            byte[] pdf = reporteService.generarReporteSolicitud(id);
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_PDF);
            headers.setContentDispositionFormData("attachment",
                "reporte_solicitud_" + id + ".pdf");
            return ResponseEntity.ok()
                .headers(headers)
                .body(pdf);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        }
    }
}
