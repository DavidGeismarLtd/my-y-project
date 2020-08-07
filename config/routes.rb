Rails.application.routes.draw do
  get 'verify/index'
  match(
    '/contact',
    to: 'static_pages#contact', via: %i[get post], as: :contact
  )
  get 'about', to: 'static_pages#about'
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
