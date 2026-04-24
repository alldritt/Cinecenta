@preconcurrency import TVServices

@objc(TopShelfContentProvider)
final class TopShelfContentProvider: TVTopShelfContentProvider, Sendable {

    override func loadTopShelfContent() async -> TVTopShelfContent? {
        let service = CinecentaService()

        guard let movies = try? await service.fetchMovies() else {
            return nil
        }

        let upcoming = movies.filter { $0.nextShowtime != nil }
        guard !upcoming.isEmpty else { return nil }

        var items: [TVTopShelfSectionedItem] = []

        for movie in upcoming.prefix(6) {
            let item = TVTopShelfSectionedItem(identifier: movie.id.uuidString)
            item.title = movie.displayTitle
            item.imageShape = .poster

            if let posterURL = movie.bestPosterURL {
                item.setImageURL(posterURL, for: .screenScale1x)
                item.setImageURL(posterURL, for: .screenScale2x)
            }

            if let encodedTitle = movie.title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
               let deepLink = URL(string: "cinecenta://movie?title=\(encodedTitle)") {
                item.playAction = TVTopShelfAction(url: deepLink)
                item.displayAction = TVTopShelfAction(url: deepLink)
            }

            items.append(item)
        }

        guard !items.isEmpty else { return nil }

        let section = TVTopShelfItemCollection(items: items)
        section.title = "Now Showing at Cinecenta"

        return TVTopShelfSectionedContent(sections: [section])
    }
}
