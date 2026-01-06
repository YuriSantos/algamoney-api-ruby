class Pessoa < ApplicationRecord
  self.table_name = 'pessoa'
  self.primary_key = 'codigo'

  validates :nome, presence: true

  belongs_to :cidade, foreign_key: 'codigo_cidade', optional: true
  has_many :contatos, foreign_key: 'codigo_pessoa', dependent: :destroy
  has_many :lancamentos, foreign_key: 'codigo_pessoa'

  accepts_nested_attributes_for :contatos, allow_destroy: true

  # Endereco fields (embedded in pessoa table)
  # logradouro, numero, complemento, bairro, cep, codigo_cidade
end
