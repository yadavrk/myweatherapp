class WeatherSearchController < ApplicationController
  def search
    @details = nil
    @cached = true
    @address = params[:query]
    if @address.present?
      location = get_location(@address)
      coordinates = location.try(:coordinates)
      zipcode = location.try(:postal_code)
      #read cache data
      @details = Rails.cache.read(zipcode) if zipcode.present?
      if @details.nil?
        @cached = false
        @details = weather_details(coordinates.first, coordinates.last) if coordinates.present?
        #write cache
        Rails.cache.write(zipcode, @details, expires_in: 30.minute) if zipcode.present?
      end
    end
  end

  private
  #get location details from address
  def get_location(address)
    locations = Geocoder.search(address)
    locations.try(:first)
  end

  #call weather api to get weather details using latitude longitude
  def weather_details(latitude, longitude)
    url = "https://api.open-meteo.com/v1/forecast?latitude=#{latitude}&longitude=#{longitude}&hourly=temperature_2m&daily=temperature_2m_max&daily=temperature_2m_min&current=temperature_2m"
    response = HTTParty.get(url)
    JSON.parse(response.body)
  end
end
