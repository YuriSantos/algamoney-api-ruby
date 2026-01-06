class LancamentoSerializer < ActiveModel::Serializer
  attributes :codigo, :descricao, :data_vencimento, :data_pagamento, :valor, :observacao, :tipo, :anexo

  belongs_to :categoria
  belongs_to :pessoa
end
