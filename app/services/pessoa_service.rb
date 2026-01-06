class PessoaService
  def salvar(params)
    pessoa = Pessoa.new(params.except(:contatos_attributes))

    ActiveRecord::Base.transaction do
      pessoa.save!

      if params[:contatos_attributes].present?
        params[:contatos_attributes].each do |contato_params|
          pessoa.contatos.create!(contato_params.except(:_destroy))
        end
      end
    end

    pessoa.reload
  end

  def atualizar(pessoa, params)
    ActiveRecord::Base.transaction do
      pessoa.update!(params.except(:contatos_attributes))

      if params[:contatos_attributes].present?
        params[:contatos_attributes].each do |contato_params|
          if contato_params[:_destroy] == true || contato_params[:_destroy] == '1'
            pessoa.contatos.find_by(codigo: contato_params[:codigo])&.destroy
          elsif contato_params[:codigo].present?
            contato = pessoa.contatos.find_by(codigo: contato_params[:codigo])
            contato&.update!(contato_params.except(:codigo, :_destroy))
          else
            pessoa.contatos.create!(contato_params.except(:_destroy))
          end
        end
      end
    end

    pessoa.reload
  end
end
