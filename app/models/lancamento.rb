class Lancamento < ApplicationRecord
  self.table_name = 'lancamento'
  self.primary_key = 'codigo'

  enum :tipo, { RECEITA: 'RECEITA', DESPESA: 'DESPESA' }

  validates :descricao, presence: true, length: { maximum: 100 }
  validates :data_vencimento, presence: true
  validates :valor, presence: true, numericality: { greater_than: 0 }
  validates :tipo, presence: true

  belongs_to :categoria, foreign_key: 'codigo_categoria'
  belongs_to :pessoa, foreign_key: 'codigo_pessoa'

  scope :vencidos, -> { where('data_vencimento <= ? AND data_pagamento IS NULL', Date.today) }
  scope :por_mes, ->(data) {
    inicio = data.beginning_of_month
    fim = data.end_of_month
    where(data_vencimento: inicio..fim)
  }

  def url_anexo
    return nil if anexo.blank?
    # Configurar URL do S3
    "https://#{Rails.application.config.s3_bucket}.s3.amazonaws.com/#{anexo}"
  end
end
