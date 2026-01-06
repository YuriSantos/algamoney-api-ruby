class AuthController < ApplicationController
  skip_before_action :authenticate_request, only: [:login]

  def login
    usuario = Usuario.find_by(email: params[:email])

    if usuario&.authenticate(params[:senha])
      payload = { user_id: usuario.codigo, email: usuario.email, nome: usuario.nome }
      token = JsonWebToken.encode(payload, 30.minutes.from_now)
      render json: {
        access_token: token,
        token_type: 'Bearer',
        expires_in: 30 * 60 # 30 minutos
      }
    else
      render json: { error: 'Email ou senha inválidos' }, status: :unauthorized
    end
  end
end
