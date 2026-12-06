package br.edu.ifto.tarefas;

import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/tarefas")
@CrossOrigin(origins = "*")
public class TarefaController {

    private final TarefaRepository repository;

    public TarefaController(TarefaRepository repository) {
        this.repository = repository;
    }

    // GET /api/tarefas
    @GetMapping
    public List<Tarefa> listar() {
        return repository.findAll(Sort.by(Sort.Direction.DESC, "id"));
    }

    // POST /api/tarefas
    @PostMapping
    public ResponseEntity<Tarefa> criar(@Valid @RequestBody Tarefa tarefa) {
        tarefa.setId(null);
        tarefa.setCriadaEm(java.time.LocalDateTime.now());
        return ResponseEntity.status(HttpStatus.CREATED).body(repository.save(tarefa));
    }

    // PUT /api/tarefas/{id}  (atualiza, ex.: marcar como concluída)
    @PutMapping("/{id}")
    public ResponseEntity<Tarefa> atualizar(@PathVariable Long id, @Valid @RequestBody Tarefa dados) {
        return repository.findById(id).map(t -> {
            t.setTitulo(dados.getTitulo());
            t.setDescricao(dados.getDescricao());
            t.setConcluida(dados.isConcluida());
            return ResponseEntity.ok(repository.save(t));
        }).orElse(ResponseEntity.notFound().build());
    }

    // DELETE /api/tarefas/{id}
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> remover(@PathVariable Long id) {
        if (!repository.existsById(id)) return ResponseEntity.notFound().build();
        repository.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String, String> validacao(MethodArgumentNotValidException ex) {
        String msg = ex.getBindingResult().getFieldErrors().get(0).getDefaultMessage();
        return Map.of("erro", msg);
    }
}
