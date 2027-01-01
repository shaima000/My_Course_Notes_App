import 'package:flutter/material.dart';
import 'package:notes_app/models/note.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AddNotePage extends StatefulWidget {
  final Note? note;
  const AddNotePage({super.key, this.note});

  //final Function(Note) onNewNoteAdded;

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _body = '';
  String _category = 'Lecture Note';
  DateTime? _event;
  Uint8List? _imgBytes;
  String? _imgName;
   


  final List<String> categories = [
    'Lecture Note',
    'Important Date',
    'Announcement',
    'Resource',
    'General Note',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _category = widget.note!.category;
      _event = widget.note!.event;
    }
  }

  //final titleContrller = TextEditingController();
  //final bodyController = TextEditingController();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _event ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2028),
    );

    if (picked != null) {
      setState(() {
        _event = picked;
      });
    }
  }

  Future<void> _pickImg() async{
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70
    );

    if (picked != null){
      final bytes = await picked.readAsBytes();
      setState((){
        _imgBytes = bytes;
        _imgName = picked.name;
      });
    }
  }



  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;

    if (_category == 'Important Date' && _event == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pick a date')));
    }
    form.save();
    Navigator.pop(
      context,
      Note(
        id: widget.note?.id,
        title: _title,
        body: _body,
        category: _category,
        event: _category == 'Important Date' ? _event : null,
        isBookmarked: widget.note?.isBookmarked ?? false,
        pickedImgBytes: _imgBytes,
        pickedImgName: _imgName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: widget.note?.title,
                style: const TextStyle(fontSize: 26),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a title'
                    : null,
                onSaved: (value) => _title = value!.trim(),
              ),

              SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _category = value!;
                  });
                },
                validator: (value) =>
                    value == null ? 'Select a category' : null,
                onSaved: (value) => _category = value!,
              ),

              const SizedBox(height: 20),
              if (_category == 'Important Date')
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _event == null
                        ? 'Pick date'
                        : '${_event!.day}/${_event!.month}/${_event!.year}',
                  ),
                ),

              //SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  initialValue: widget.note?.body,
                  textAlignVertical: TextAlignVertical.top,
                  expands: true,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: 'start typing..',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Enter note content'
                      : null,
                  onSaved: (value) => _body = value!.trim(),
                ),
              ),

              const SizedBox(height: 16),

              TextButton.icon(
                onPressed: _pickImg,
                icon: const Icon(Icons.image),
                label: Text( _imgBytes == null ?'Add Image' : 'Change Image'),
              ),
              if (_imgBytes != null)
                Image.memory(_imgBytes!, height: 100),

              const SizedBox(height: 16),

              TextButton(onPressed: _submit, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
