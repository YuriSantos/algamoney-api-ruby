class CidadesController < ApplicationController
  def index
    cidades = Cidade.where(codigo_estado: params[:estado])
    render json: cidades
  end
end
