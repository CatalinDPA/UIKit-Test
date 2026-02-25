import UIKit
import SwiftData

class FilmViewModel {
    var container: ModelContainer?
    var isLoading = false
    let apikey = "Por seguridad la que quitado"

    init() {
        if container == nil {
            container = try! ModelContainer(for: FilmData.self)
        }
    }


    func getPopularFilms(isWifiOn: Bool, page: String = "1") async throws -> PopularFilm {
        if !isWifiOn {
            throw FilmError.invalidResponse
        }
        isLoading = true
        let endpoint = "https://api.themoviedb.org/3/movie/popular"
        guard let url = URL(string: endpoint) else {
            isLoading = false
            throw FilmError.invalidUrl
        }
        var components = URLComponents(url: url, resolvingAgainstBaseURL: true)!
        let queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: page)
        ]

        components.queryItems = components.queryItems
            .map { $0 + queryItems} ?? queryItems
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        request.timeoutInterval = 10
        request.allHTTPHeaderFields = [
            "accept": "application/json",
            "Authorization": "Bearer \(apikey)"
        ]

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            if let response = response as? HTTPURLResponse {
                print(response.statusCode)
            }
            isLoading = false
            throw FilmError.invalidResponse
        }
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let films = try decoder.decode(PopularFilm.self, from: data)
            if page != "1" { try? await Task.sleep(nanoseconds: 1 * 1_000_000_000) }
            isLoading = false
            return films
        } catch {
            isLoading = false
            throw FilmError.invalidData
        }
    }

    func loadFavFilms() -> [Film] {
        let descriptor = FetchDescriptor<FilmData>()
        let filmDataList = try! container?.mainContext
            .fetch(descriptor) ?? []
        FavoriteFilmsCollectionViewController().collectionView.reloadData()
        let films = filmDataList.map { film in
            film.toFilm()
        }
        return films
    }

    func addFavFilm(_ film: Film) {
        let data = FilmData(
            id: film.id,
            backdropPath: film.backdropPath,
            posterPath: film.posterPath,
            title: film.title,
            overview: film.overview,
            releaseDate: film.releaseDate,
            voteAverage: film.voteAverage
        )
        container?.mainContext.insert(data)
        do {
            try container?.mainContext.save()
            print("Saved")
        } catch {
            fatalError("Error saving model FilmData")
        }
    }

    func delFavFilm(_ film: Film) {
        let descriptor = FetchDescriptor<FilmData>(
            predicate: #Predicate { $0.id == film.id}
        )
        do {
            if let filmToDelete = try container?.mainContext.fetch(descriptor).first {
                container?.mainContext.delete(filmToDelete)
                try container?.mainContext.save()
                print("Deleted")
            }
        } catch {
            fatalError("Error deleting model FilmData")
        }
    }
}
