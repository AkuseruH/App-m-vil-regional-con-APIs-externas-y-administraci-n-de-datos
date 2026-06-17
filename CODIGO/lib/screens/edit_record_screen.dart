import 'package:flutter/material.dart';
import '../services/supabase_manager.dart';
import '../models/nota_personal.dart';

class EditRecordScreen extends StatefulWidget {
  final NotaPersonal? nota;

  const EditRecordScreen({super.key, this.nota});

  @override
  State<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends State<EditRecordScreen> {
  final SupabaseManager _supabaseManager = SupabaseManager();
  
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _contenidoController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.nota?.titulo ?? '');
    _contenidoController = TextEditingController(text: widget.nota?.contenido ?? '');
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _contenidoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      if (widget.nota == null) {
        // Crear nueva nota
        final nuevaNota = NotaPersonal(
          titulo: _tituloController.text,
          contenido: _contenidoController.text,
          moduloReferencia: 'General',
          usuarioId: '00000000-0000-0000-0000-000000000123',
        );
        await _supabaseManager.insertarNota(nuevaNota);
      } else {
        // Editar nota existente
        await _supabaseManager.actualizarNota(
          widget.nota!.id!,
          {
            'titulo': _tituloController.text,
            'contenido': _contenidoController.text,
          },
        );
      }
      
      if (mounted) {
        Navigator.pop(context); // Regresar a la pantalla anterior
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.nota != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar Nota' : 'Nueva Nota')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextFormField(
                  controller: _contenidoController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: 'Contenido',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _guardar,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEditing ? 'Actualizar' : 'Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
