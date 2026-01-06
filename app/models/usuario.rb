class Usuario < ApplicationRecord
  self.table_name = 'usuario'
  self.primary_key = 'codigo'

  validates :nome, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  has_and_belongs_to_many :permissoes,
    join_table: 'usuario_permissao',
    foreign_key: 'codigo_usuario',
    association_foreign_key: 'codigo_permissao'

  def has_permission?(permission_name)
    permissoes.exists?(descricao: permission_name)
  end

  # Autenticação usando o campo 'senha' do banco (BCrypt hash)
  def authenticate(password)
    BCrypt::Password.new(senha) == password
  rescue BCrypt::Errors::InvalidHash
    false
  end
end
