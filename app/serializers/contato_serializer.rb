class ContatoSerializer < ActiveModel::Serializer
  attributes :codigo, :nome, :email, :telefone
end
