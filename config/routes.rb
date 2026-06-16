Rails.application.routes.draw do
  get "weather_search/search"
  root "weather_search#search"
end
