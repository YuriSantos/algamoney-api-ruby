class JsonWebToken
  SECRET_KEY = Rails.application.credentials.secret_key_base || ENV['JWT_SECRET'] || 'algamoney-secret-key'

  def self.encode(payload, exp = 24.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET_KEY, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: 'HS256' })
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::ExpiredSignature
    raise JWT::DecodeError, 'Token expirado'
  rescue JWT::DecodeError => e
    raise JWT::DecodeError, e.message
  end
end
