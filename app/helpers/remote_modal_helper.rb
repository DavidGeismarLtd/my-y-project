module RemoteModalHelper
  def data_remote_modal
    {
      controller: 'remote-modal',
      action: 'ajax:success->remote-modal#display click->remote-modal#spinner'
    }
  end
end
