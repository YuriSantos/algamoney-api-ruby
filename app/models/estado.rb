class Estado < ApplicationRecord
  self.table_name = 'estado'
  self.primary_key = 'codigo'

  validates :nome, presence: true

  has_many :cidades, foreign_key: 'codigo_estado'
end
