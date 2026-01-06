class CategoriasController < ApplicationController
  before_action :set_categoria, only: [:show]
  before_action -> { authorize_permission('ROLE_PESQUISAR_CATEGORIA') }, only: [:index, :show]
  before_action -> { authorize_permission('ROLE_CADASTRAR_CATEGORIA') }, only: [:create]

  def index
    categorias = Categoria.all
    render json: categorias
  end

  def show
    render json: @categoria
  end

  def create
    categoria = Categoria.new(categoria_params)
    categoria.save!
    render json: categoria, status: :created, location: categoria_url(categoria)
  end

  private

  def set_categoria
    @categoria = Categoria.find(params[:id])
  end

  def categoria_params
    params.require(:categoria).permit(:nome)
  end
end
