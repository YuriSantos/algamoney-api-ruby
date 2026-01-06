class Permissao < ApplicationRecord
  self.table_name = 'permissao'
  self.primary_key = 'codigo'

  validates :descricao, presence: true, uniqueness: true

  has_and_belongs_to_many :usuarios,
    join_table: 'usuario_permissao',
    foreign_key: 'codigo_permissao',
    association_foreign_key: 'codigo_usuario'
end
