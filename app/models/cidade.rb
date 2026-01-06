class Cidade < ApplicationRecord
  self.table_name = 'cidade'
  self.primary_key = 'codigo'

  validates :nome, presence: true

  belongs_to :estado, foreign_key: 'codigo_estado'
end
