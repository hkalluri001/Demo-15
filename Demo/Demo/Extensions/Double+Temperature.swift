import Foundation

extension Double {
    /// Converts a temperature value from Kelvin to Fahrenheit.
    /// Formula: (K - 273.15) * 9/5 + 32
    var kelvinToFahrenheit: Double {
        (self - 273.15) * 9 / 5 + 32
    }

    /// Converts a temperature value from Kelvin to Celsius.
    /// Formula: K - 273.15
    var kelvinToCelsius: Double {
        self - 273.15
    }
}
