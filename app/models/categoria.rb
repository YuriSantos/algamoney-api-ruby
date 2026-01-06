class Categoria < ApplicationRecord
  self.table_name = 'categoria'
  self.primary_key = 'codigo'

  validates :nome, presence: true, length: { minimum: 3, maximum: 50 }

  has_many :lancamentos, foreign_key: 'codigo_categoria'
end
