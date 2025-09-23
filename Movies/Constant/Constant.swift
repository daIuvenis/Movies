//
//  Constant.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

enum Constant {
    enum API {
        static let apiKey = "b53b8980b2e7b9e826e160165e415984"
        static let bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJiNTNiODk4MGIyZTdiOWU4MjZlMTYwMTY1ZTQxNTk4NCIsIm5iZiI6MTc1Nzg0MzAzMi4xODMsInN1YiI6IjY4YzY4ZTU4OWZjOWNlZDQyMWYyMWI4MyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.9PuGo1k4uBLGdBUnz6vvA1tCrAg6B6p_hdu6egHF3P0"
        static let baseURL = "https://api.themoviedb.org/3"
        static let baseImageURL = "https://image.tmdb.org/t/p/"
    }
    
    enum LoginPage {
        static let errorFillAllFields = "Please fill all fields with valid data"
    }
}
