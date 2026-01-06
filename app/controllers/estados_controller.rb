class EstadosController < ApplicationController
  def index
    estados = Estado.all
    render json: estados
  end
end
