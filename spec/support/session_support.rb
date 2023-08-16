module Test
  module SessionSupport
    def set_session(vars = {})
      post 'http://subdomain.lvh.me:3000/test/session', params: { session_vars: vars }
      expect(response).to have_http_status(:created)
    end
  end
end
