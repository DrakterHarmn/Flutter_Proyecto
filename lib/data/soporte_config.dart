class SupportContact {
  const SupportContact({required this.label, required this.value});

  final String label;
  final String value;
  bool get available => value.trim().isNotEmpty;
}

class HelpQuestion {
  const HelpQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    this.example = false,
  });

  final String id;
  final String category;
  final String question;
  final String answer;
  final bool example;
}

class SoporteConfig {
  const SoporteConfig({
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.insurer,
    required this.policy,
    required this.emergencyNumbers,
    required this.faq,
  });

  final SupportContact phone;
  final SupportContact whatsapp;
  final SupportContact email;
  final String insurer;
  final String policy;
  final List<(String, String)> emergencyNumbers;
  final List<HelpQuestion> faq;
}

/// TODO: verificar 105, 116 y 106 en fuentes oficiales del Estado antes
/// de entregar o publicar la app. Son números visibles/copiables; no llaman.
const soporteConfig = SoporteConfig(
  phone: SupportContact(label: 'Teléfono', value: ''),
  whatsapp: SupportContact(label: 'WhatsApp', value: ''),
  email: SupportContact(label: 'Correo', value: ''),
  insurer: 'EJEMPLO — reemplaza',
  policy: 'EJEMPLO — reemplaza',
  emergencyNumbers: [
    ('Policía', '105'),
    ('Bomberos', '116'),
    ('Ambulancia SAMU', '106'),
  ],
  faq: [
    HelpQuestion(
      id: 'reserve',
      category: 'Reservas',
      question: '¿Cómo reservo un vehículo?',
      answer: 'Abre un vehículo, elige las fechas y la empresa de recojo. La solicitud se guarda como Pendiente en este teléfono; la app no confirma disponibilidad ni cobra.',
    ),
    HelpQuestion(
      id: 'cancel',
      category: 'Reservas',
      question: '¿Cómo cancelo una reserva?',
      answer: 'Entra a Reservas y usa Cancelar solicitud. Solo se pueden cancelar solicitudes pendientes que todavía no hayan sido aceptadas.',
    ),
    HelpQuestion(
      id: 'history',
      category: 'Reservas',
      question: '¿Cómo veo el historial?',
      answer: 'Abre la pestaña Reservas y selecciona Historial.',
    ),
    HelpQuestion(
      id: 'states',
      category: 'Reservas',
      question: '¿Qué significan Pendiente, Cancelada y Finalizada?',
      answer: 'Pendiente: solicitud guardada en este teléfono y sin confirmación de la empresa. Cancelada: solicitud cancelada. Finalizada: la fecha de entrega ya pasó; no implica confirmación de alquiler.',
    ),
    HelpQuestion(
      id: 'favorites',
      category: 'Cuenta',
      question: '¿Cómo guardo favoritos?',
      answer: 'Toca el corazón de un vehículo. Encontrarás los guardados en la pestaña Favoritos.',
    ),
    HelpQuestion(
      id: 'dark-mode',
      category: 'Cuenta',
      question: '¿Cómo activo el modo oscuro?',
      answer: 'Abre Perfil y activa el interruptor Modo oscuro. La preferencia se guarda en este teléfono.',
    ),
    HelpQuestion(
      id: 'payments',
      category: 'Pagos',
      question: '¿Qué métodos de pago se aceptan?',
      answer: 'EJEMPLO — reemplaza con información confirmada por la empresa.',
      example: true,
    ),
    HelpQuestion(
      id: 'insurance',
      category: 'Seguro',
      question: '¿Qué cobertura incluye el alquiler?',
      answer: 'EJEMPLO — reemplaza con condiciones verificadas de la aseguradora y la póliza.',
      example: true,
    ),
    HelpQuestion(
      id: 'fines',
      category: 'Seguro',
      question: '¿Cómo se gestionan las multas?',
      answer:
          'EJEMPLO — reemplaza con el procedimiento confirmado por la empresa.',
      example: true,
    ),
    HelpQuestion(
      id: 'guarantee',
      category: 'Pagos',
      question: '¿Se solicita garantía o depósito?',
      answer: 'EJEMPLO — reemplaza con información confirmada por la empresa.',
      example: true,
    ),
  ],
);
