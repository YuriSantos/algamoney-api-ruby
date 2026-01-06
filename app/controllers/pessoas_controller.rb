class PessoasController < ApplicationController
  before_action :set_pessoa, only: [:show, :update, :destroy, :atualizar_ativo]
  before_action -> { authorize_permission('ROLE_PESQUISAR_PESSOA') }, only: [:index, :show]
  before_action -> { authorize_permission('ROLE_CADASTRAR_PESSOA') }, only: [:create, :update, :atualizar_ativo]
  before_action -> { authorize_permission('ROLE_REMOVER_PESSOA') }, only: [:destroy]

  def index
    pessoas = Pessoa.includes(:contatos, :cidade)

    if params[:nome].present?
      pessoas = pessoas.where('nome LIKE ?', "%#{params[:nome]}%")
    end

    result = paginate(pessoas.order(:nome))
    render json: result
  end

  def show
    render json: @pessoa, include: [:contatos]
  end

  def create
    pessoa = PessoaService.new.salvar(pessoa_params)
    render json: pessoa, status: :created, location: pessoa_url(pessoa)
  end

  def update
    pessoa = PessoaService.new.atualizar(@pessoa, pessoa_params)
    render json: pessoa
  end

  def destroy
    @pessoa.destroy!
    head :no_content
  end

  def atualizar_ativo
    @pessoa.update!(ativo: params[:ativo])
    head :no_content
  end

  private

  def set_pessoa
    @pessoa = Pessoa.includes(:contatos).find(params[:id])
  end

  def pessoa_params
    params.require(:pessoa).permit(
      :nome, :ativo, :logradouro, :numero, :complemento, :bairro, :cep, :codigo_cidade,
      contatos_attributes: [:codigo, :nome, :email, :telefone, :_destroy]
    )
  end
end
