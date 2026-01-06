class CidadeSerializer < ActiveModel::Serializer
  attributes :codigo, :nome

  belongs_to :estado
end
