class PessoaSerializer < ActiveModel::Serializer
  attributes :codigo, :nome, :ativo, :logradouro, :numero, :complemento, :bairro, :cep

  has_many :contatos
  belongs_to :cidade
end
