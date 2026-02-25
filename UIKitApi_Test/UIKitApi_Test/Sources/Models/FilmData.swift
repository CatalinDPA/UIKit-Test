import Foundation
import SwiftData

@Model
class FilmData {
    var id: Int
    var backdropPath: String?
    var posterPath: String?
    var title: String
    var overview: String
    var releaseDate: String
    var voteAverage: Float

    init(
        id: Int,
        backdropPath: String? = nil,
        posterPath: String? = nil,
        title: String,
        overview: String,
        releaseDate: String,
        voteAverage: Float
    ) {
        self.id = id
        self.backdropPath = backdropPath
        self.posterPath = posterPath
        self.title = title
        self.overview = overview
        self.releaseDate = releaseDate
        self.voteAverage = voteAverage
    }

    func toFilm() -> Film {
        return Film(
            id: id,
            backdropPath: backdropPath,
            posterPath: posterPath,
            title: title,
            overview: overview,
            releaseDate: releaseDate,
            voteAverage: voteAverage
        )
    }
}
