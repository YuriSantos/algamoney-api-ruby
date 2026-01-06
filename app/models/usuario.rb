class Usuario < ApplicationRecord
  self.table_name = 'usuario'
  self.primary_key = 'codigo'

  has_secure_password

  validates :nome, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  has_and_belongs_to_many :permissoes,
    join_table: 'usuario_permissao',
    foreign_key: 'codigo_usuario',
    association_foreign_key: 'codigo_permissao'

  def has_permission?(permission_name)
    permissoes.exists?(descricao: permission_name)
  end
end
