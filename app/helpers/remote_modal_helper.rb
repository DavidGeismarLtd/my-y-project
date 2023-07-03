module RemoteModalHelper
  def data_remote_modal
    {
      controller: 'remote-modal-button',
      action: 'ajax:success->remote-modal-button#displayModal click->remote-modal-button#showSpinner'
    }
  end
end
