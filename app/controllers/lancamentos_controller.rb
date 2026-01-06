class LancamentosController < ApplicationController
  before_action :set_lancamento, only: [:show, :update, :destroy]
  before_action -> { authorize_permission('ROLE_PESQUISAR_LANCAMENTO') }, only: [:index, :show, :resumo, :estatisticas_por_categoria, :estatisticas_por_dia, :relatorio_por_pessoa]
  before_action -> { authorize_permission('ROLE_CADASTRAR_LANCAMENTO') }, only: [:create, :update]
  before_action -> { authorize_permission('ROLE_REMOVER_LANCAMENTO') }, only: [:destroy]

  def index
    lancamentos = Lancamento.includes(:categoria, :pessoa)
    lancamentos = apply_filters(lancamentos)

    result = paginate(lancamentos.order(:data_vencimento))
    render json: result
  end

  def resumo
    lancamentos = Lancamento.includes(:categoria, :pessoa)
    lancamentos = apply_filters(lancamentos)

    result = paginate(lancamentos.order(:data_vencimento))
    result[:content] = result[:content].map do |l|
      {
        codigo: l.codigo,
        descricao: l.descricao,
        data_vencimento: l.data_vencimento,
        data_pagamento: l.data_pagamento,
        valor: l.valor,
        tipo: l.tipo,
        categoria: l.categoria.nome,
        pessoa: l.pessoa.nome
      }
    end
    render json: result
  end

  def show
    render json: @lancamento, include: [:categoria, :pessoa]
  end

  def create
    lancamento = LancamentoService.new.salvar(lancamento_params)
    render json: lancamento, status: :created, location: lancamento_url(lancamento)
  end

  def update
    lancamento = LancamentoService.new.atualizar(@lancamento, lancamento_params)
    render json: lancamento
  end

  def destroy
    @lancamento.destroy!
    head :no_content
  end

  def estatisticas_por_categoria
    mes = Date.parse(params[:mes_referencia])
    estatisticas = Lancamento.por_mes(mes)
      .group(:codigo_categoria)
      .joins(:categoria)
      .select('categoria.nome as categoria_nome, SUM(lancamento.valor) as total')

    render json: estatisticas.map { |e| { categoria: e.categoria_nome, total: e.total } }
  end

  def estatisticas_por_dia
    mes = Date.parse(params[:mes_referencia])
    estatisticas = Lancamento.por_mes(mes)
      .group(:tipo, :data_vencimento)
      .select('tipo, data_vencimento as dia, SUM(valor) as total')

    render json: estatisticas.map { |e| { tipo: e.tipo, dia: e.dia, total: e.total } }
  end

  def relatorio_por_pessoa
    # TODO: Implementar geração de PDF
    render json: { error: 'Relatório PDF não implementado' }, status: :not_implemented
  end

  private

  def set_lancamento
    @lancamento = Lancamento.find(params[:id])
  end

  def lancamento_params
    params.require(:lancamento).permit(
      :descricao, :data_vencimento, :data_pagamento, :valor, :observacao, :tipo, :anexo,
      :codigo_categoria, :codigo_pessoa
    )
  end

  def apply_filters(lancamentos)
    if params[:descricao].present?
      lancamentos = lancamentos.where('descricao LIKE ?', "%#{params[:descricao]}%")
    end
    if params[:data_vencimento_de].present?
      lancamentos = lancamentos.where('data_vencimento >= ?', params[:data_vencimento_de])
    end
    if params[:data_vencimento_ate].present?
      lancamentos = lancamentos.where('data_vencimento <= ?', params[:data_vencimento_ate])
    end
    lancamentos
  end
end
