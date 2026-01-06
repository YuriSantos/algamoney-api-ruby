Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication
  post 'oauth/token', to: 'auth#login'

  # Categorias
  resources :categorias, only: [:index, :show, :create], param: :codigo

  # Pessoas
  resources :pessoas, param: :codigo do
    member do
      put :ativo, to: 'pessoas#atualizar_ativo'
    end
  end

  # Lancamentos
  resources :lancamentos, param: :codigo do
    collection do
      get :resumo
      get 'estatisticas/por-categoria', to: 'lancamentos#estatisticas_por_categoria'
      get 'estatisticas/por-dia', to: 'lancamentos#estatisticas_por_dia'
      get 'relatorios/por-pessoa', to: 'lancamentos#relatorio_por_pessoa'
    end
  end

  # Estados e Cidades
  resources :estados, only: [:index], param: :codigo
  resources :cidades, only: [:index], param: :codigo
end
