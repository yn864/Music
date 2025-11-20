import Foundation

// MARK: - Song
struct Song: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let artistID: Artist.ID
    let albumID: Album.ID
    let duration: TimeInterval? // в секундах
    let artworkURL: String?
    var isLiked: Bool
    let localFilePath: String?
    
    func hash(into hasher: inout Hasher) {
           hasher.combine(id)
       }
    
    static func == (lhs: Song, rhs: Song) -> Bool {
            return lhs.id == rhs.id
        }
}
