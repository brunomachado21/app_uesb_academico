/// 1. CLASSE ABSTRATA:
/// Funciona como um contrato ou molde base da hierarquia de entidades.
/// Não pode ser instanciada diretamente por 'Pessoa()'.
/// Obriga a implementação ou herança por subclasses concretas.
abstract class Pessoa {
  /// Atributo privado indicado pelo prefixo underscore '_'.
  /// O modificador 'late' assegura ao compilador do Dart (com Sound Null Safety)
  /// que a variável será inicializada antes de seu primeiro uso real.
  late int _id;

  /// Atributo público de instância: pode ser lido e alterado diretamente.
  String nome;

  /// Construtor posicional com atribuição automática direta ('this.nome').
  Pessoa(this.nome);

  /// GETTER: Método acessor que permite leitura do atributo privado '_id' por classes externas.
  int get id => _id;

  /// SETTER: Porta de controle de entrada para atribuição de valor.
  /// Contém barreira de validação para impedir dados inconsistentes no domínio da aplicação.
  set id(int novoId) {
    if (novoId > 0) {
      _id = novoId;
    } else {
      throw ArgumentError('O identificador deve ser estritamente positivo.');
    }
  }
}

/// 2. MIXIN:
/// Permite injetar atributos e métodos reutilizáveis em classes distintas
/// sem exigir herança múltipla (mecanismo não permitido na linguagem Dart).
mixin Ano {
  late int _ano;

  int get ano => _ano;

  set ano(int novoAno) {
    if (novoAno >= 2020 && novoAno <= DateTime.now().year + 1) {
      _ano = novoAno;
    } else {
      throw ArgumentError(
        'Ano letivo inválido (deve estar entre 2020 e o próximo ano).',
      );
    }
  }
}

/// 3. SUBCLASSE CONCRETA:
/// 'extends Pessoa': Herda os atributos e regras de encapsulamento de Pessoa.
/// 'with Ano': Acopla as funcionalidades providas pelo mixin Ano.
class Aluno extends Pessoa with Ano {
  double nota1;
  double nota2;

  Aluno({
    required String nome,
    required int id,
    required int anoLetivo,
    this.nota1 = 0.0,
    this.nota2 = 0.0,
  }) : super(nome) {
    this.id = id;
    ano = anoLetivo;
  }

  /// PROPRIEDADE CALCULADA (GETTER):
  /// Calcula a média aritmética simples sob demanda, sem duplicar dados em memória.
  double get media => (nota1 + nota2) / 2;

  /// CONVERSÃO PARA MAP:
  /// Serializa a instância em um dicionário (Map<String, dynamic>) para o Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'ano': ano,
      'nota1': nota1,
      'nota2': nota2,
      'media': media,
    };
  }

  /// CONSTRUTOR FACTORY:
  /// Reconstrói uma instância de Aluno a partir de um Map vindo do Firestore.
  factory Aluno.fromMap(Map<String, dynamic> map) {
    return Aluno(
      nome: map['nome'] as String? ?? 'Sem nome',
      id: (map['id'] as num?)?.toInt() ?? 1,
      anoLetivo: (map['ano'] as num?)?.toInt() ?? DateTime.now().year,
      nota1: (map['nota1'] as num?)?.toDouble() ?? 0.0,
      nota2: (map['nota2'] as num?)?.toDouble() ?? 0.0,
    );
  }
}