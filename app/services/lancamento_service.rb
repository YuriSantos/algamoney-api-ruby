class LancamentoService
  class PessoaInexistenteOuInativaError < StandardError; end

  def salvar(params)
    validar_pessoa(params[:codigo_pessoa])

    lancamento = Lancamento.new(params.except(:anexo))

    ActiveRecord::Base.transaction do
      if params[:anexo].present?
        lancamento.anexo = upload_anexo(params[:anexo])
      end
      lancamento.save!
    end

    lancamento
  end

  def atualizar(lancamento, params)
    validar_pessoa(params[:codigo_pessoa]) if params[:codigo_pessoa].present?

    ActiveRecord::Base.transaction do
      if params[:anexo].present?
        remover_anexo(lancamento.anexo) if lancamento.anexo.present?
        lancamento.anexo = upload_anexo(params[:anexo])
      end
      lancamento.update!(params.except(:anexo))
    end

    lancamento
  end

  def agendar_notificacoes_vencidos
    lancamentos_vencidos = Lancamento.vencidos.includes(:pessoa)

    lancamentos_vencidos.find_each do |lancamento|
      enviar_email_notificacao(lancamento)
    end
  end

  private

  def validar_pessoa(codigo_pessoa)
    pessoa = Pessoa.find_by(codigo: codigo_pessoa)

    if pessoa.nil? || !pessoa.ativo
      raise PessoaInexistenteOuInativaError, 'Pessoa inexistente ou inativa'
    end
  end

  def upload_anexo(arquivo)
    return nil unless arquivo.present?

    if defined?(Aws::S3::Client) && ENV['AWS_S3_BUCKET'].present?
      s3_client = Aws::S3::Client.new
      key = "lancamentos/#{SecureRandom.uuid}_#{arquivo.original_filename}"

      s3_client.put_object(
        bucket: ENV['AWS_S3_BUCKET'],
        key: key,
        body: arquivo.read,
        content_type: arquivo.content_type
      )

      key
    else
      # Fallback para storage local
      uploads_dir = Rails.root.join('storage', 'lancamentos')
      FileUtils.mkdir_p(uploads_dir)

      filename = "#{SecureRandom.uuid}_#{arquivo.original_filename}"
      filepath = uploads_dir.join(filename)

      File.open(filepath, 'wb') do |file|
        file.write(arquivo.read)
      end

      filename
    end
  end

  def remover_anexo(anexo_path)
    return unless anexo_path.present?

    if defined?(Aws::S3::Client) && ENV['AWS_S3_BUCKET'].present?
      s3_client = Aws::S3::Client.new
      s3_client.delete_object(
        bucket: ENV['AWS_S3_BUCKET'],
        key: anexo_path
      )
    else
      filepath = Rails.root.join('storage', 'lancamentos', anexo_path)
      File.delete(filepath) if File.exist?(filepath)
    end
  end

  def enviar_email_notificacao(lancamento)
    # TODO: Implementar envio de email com ActionMailer
    Rails.logger.info "Notificacao: Lancamento #{lancamento.codigo} vencido para #{lancamento.pessoa.nome}"
  end
end
