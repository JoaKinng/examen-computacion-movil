class ProviderModel {
  final int id;
  final String name;
  final String lastName;
  final String email;
  final String state;

  ProviderModel({
    required this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.state,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: int.tryParse(json['providerid'].toString()) ?? 0,
      name: json['provider_name']?.toString() ?? 'Sin nombre',
      lastName: json['provider_last_name']?.toString() ?? '',
      email: json['provider_mail']?.toString() ?? 'Sin correo',
      state: json['provider_state']?.toString() ?? 'Activo',
    );
  }
}