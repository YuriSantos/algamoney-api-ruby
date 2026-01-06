class Contato < ApplicationRecord
  self.table_name = 'contato'
  self.primary_key = 'codigo'

  validates :nome, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  belongs_to :pessoa, foreign_key: 'codigo_pessoa'
end
