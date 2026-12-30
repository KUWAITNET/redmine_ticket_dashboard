# frozen_string_literal: true

Rails.application.routes.draw do

  get '/ticket_dashboard',
      :to => 'ticket_dashboard#index'

end
