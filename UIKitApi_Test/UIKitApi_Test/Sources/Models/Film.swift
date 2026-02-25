import Foundation

struct Film: Codable {
    var id: Int
    var backdropPath: String?
    var posterPath: String?
    var title: String
    var overview: String
    var releaseDate: String
    var voteAverage: Float

    func createPosterUrl() -> String {
        let baseUrl = "https://image.tmdb.org/t/p/w500"
        var composedUrl: String? 
        if let posterPath = posterPath {
            composedUrl = baseUrl + posterPath
        }
        return composedUrl ?? "No image"
    }

    func createBackdropUrl() -> String {
        let baseUrl = "https://image.tmdb.org/t/p/w500"
        var composedUrl: String?
        if let backdropPath = backdropPath {
            composedUrl = baseUrl + backdropPath
        }
        return composedUrl ?? "No image"
    }
}


