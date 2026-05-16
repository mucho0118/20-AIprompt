import SwiftUI

enum ExperienceLevel: Int, CaseIterable, Codable, Identifiable {
    case untouched = 0
    case passed = 1
    case stopped = 2
    case visited = 3
    case stayed = 4
    case lived = 5

    var id: Int { rawValue }
    var points: Int { rawValue }

    var title: String {
        switch self {
        case .untouched: "未踏"
        case .passed: "通過"
        case .stopped: "接地"
        case .visited: "訪問"
        case .stayed: "宿泊"
        case .lived: "居住"
        }
    }

    var description: String {
        switch self {
        case .untouched: "まだ行っていない"
        case .passed: "移動中に通った"
        case .stopped: "駅やSAなどに降りた"
        case .visited: "観光や用事で訪れた"
        case .stayed: "宿泊した"
        case .lived: "住んだことがある"
        }
    }

    var symbolName: String {
        switch self {
        case .untouched: "circle"
        case .passed: "arrow.right.circle"
        case .stopped: "figure.stand"
        case .visited: "mappin.circle"
        case .stayed: "bed.double.circle"
        case .lived: "house.circle"
        }
    }

    var color: Color {
        switch self {
        case .untouched: Color(.systemGray5)
        case .passed: Color(red: 0.55, green: 0.63, blue: 0.70)
        case .stopped: Color(red: 0.41, green: 0.69, blue: 0.96)
        case .visited: Color(red: 0.37, green: 0.78, blue: 0.55)
        case .stayed: Color(red: 1.00, green: 0.68, blue: 0.27)
        case .lived: Color(red: 0.94, green: 0.34, blue: 0.34)
        }
    }

    var foregroundColor: Color {
        switch self {
        case .untouched: .secondary
        default: .white
        }
    }
}

struct TilePosition: Hashable {
    let row: Int
    let column: Int
}

struct Prefecture: Identifiable, Hashable {
    let id: Int
    let name: String
    let shortName: String
    let region: String
    let tile: TilePosition

    static let all: [Prefecture] = [
        Prefecture(id: 1, name: "北海道", shortName: "北海", region: "北海道", tile: TilePosition(row: 0, column: 8)),
        Prefecture(id: 2, name: "青森県", shortName: "青森", region: "東北", tile: TilePosition(row: 1, column: 7)),
        Prefecture(id: 3, name: "岩手県", shortName: "岩手", region: "東北", tile: TilePosition(row: 2, column: 8)),
        Prefecture(id: 4, name: "宮城県", shortName: "宮城", region: "東北", tile: TilePosition(row: 3, column: 8)),
        Prefecture(id: 5, name: "秋田県", shortName: "秋田", region: "東北", tile: TilePosition(row: 2, column: 6)),
        Prefecture(id: 6, name: "山形県", shortName: "山形", region: "東北", tile: TilePosition(row: 3, column: 6)),
        Prefecture(id: 7, name: "福島県", shortName: "福島", region: "東北", tile: TilePosition(row: 4, column: 7)),
        Prefecture(id: 8, name: "茨城県", shortName: "茨城", region: "関東", tile: TilePosition(row: 5, column: 8)),
        Prefecture(id: 9, name: "栃木県", shortName: "栃木", region: "関東", tile: TilePosition(row: 5, column: 7)),
        Prefecture(id: 10, name: "群馬県", shortName: "群馬", region: "関東", tile: TilePosition(row: 5, column: 6)),
        Prefecture(id: 11, name: "埼玉県", shortName: "埼玉", region: "関東", tile: TilePosition(row: 6, column: 7)),
        Prefecture(id: 12, name: "千葉県", shortName: "千葉", region: "関東", tile: TilePosition(row: 7, column: 8)),
        Prefecture(id: 13, name: "東京都", shortName: "東京", region: "関東", tile: TilePosition(row: 7, column: 7)),
        Prefecture(id: 14, name: "神奈川県", shortName: "神奈", region: "関東", tile: TilePosition(row: 8, column: 7)),
        Prefecture(id: 15, name: "新潟県", shortName: "新潟", region: "中部", tile: TilePosition(row: 4, column: 5)),
        Prefecture(id: 16, name: "富山県", shortName: "富山", region: "中部", tile: TilePosition(row: 5, column: 4)),
        Prefecture(id: 17, name: "石川県", shortName: "石川", region: "中部", tile: TilePosition(row: 5, column: 3)),
        Prefecture(id: 18, name: "福井県", shortName: "福井", region: "中部", tile: TilePosition(row: 6, column: 3)),
        Prefecture(id: 19, name: "山梨県", shortName: "山梨", region: "中部", tile: TilePosition(row: 7, column: 6)),
        Prefecture(id: 20, name: "長野県", shortName: "長野", region: "中部", tile: TilePosition(row: 6, column: 5)),
        Prefecture(id: 21, name: "岐阜県", shortName: "岐阜", region: "中部", tile: TilePosition(row: 7, column: 4)),
        Prefecture(id: 22, name: "静岡県", shortName: "静岡", region: "中部", tile: TilePosition(row: 8, column: 5)),
        Prefecture(id: 23, name: "愛知県", shortName: "愛知", region: "中部", tile: TilePosition(row: 8, column: 4)),
        Prefecture(id: 24, name: "三重県", shortName: "三重", region: "近畿", tile: TilePosition(row: 9, column: 4)),
        Prefecture(id: 25, name: "滋賀県", shortName: "滋賀", region: "近畿", tile: TilePosition(row: 7, column: 3)),
        Prefecture(id: 26, name: "京都府", shortName: "京都", region: "近畿", tile: TilePosition(row: 8, column: 2)),
        Prefecture(id: 27, name: "大阪府", shortName: "大阪", region: "近畿", tile: TilePosition(row: 9, column: 2)),
        Prefecture(id: 28, name: "兵庫県", shortName: "兵庫", region: "近畿", tile: TilePosition(row: 9, column: 1)),
        Prefecture(id: 29, name: "奈良県", shortName: "奈良", region: "近畿", tile: TilePosition(row: 9, column: 3)),
        Prefecture(id: 30, name: "和歌山県", shortName: "和歌", region: "近畿", tile: TilePosition(row: 10, column: 2)),
        Prefecture(id: 31, name: "鳥取県", shortName: "鳥取", region: "中国", tile: TilePosition(row: 8, column: 0)),
        Prefecture(id: 32, name: "島根県", shortName: "島根", region: "中国", tile: TilePosition(row: 9, column: 0)),
        Prefecture(id: 33, name: "岡山県", shortName: "岡山", region: "中国", tile: TilePosition(row: 10, column: 1)),
        Prefecture(id: 34, name: "広島県", shortName: "広島", region: "中国", tile: TilePosition(row: 10, column: 0)),
        Prefecture(id: 35, name: "山口県", shortName: "山口", region: "中国", tile: TilePosition(row: 11, column: 0)),
        Prefecture(id: 36, name: "徳島県", shortName: "徳島", region: "四国", tile: TilePosition(row: 12, column: 2)),
        Prefecture(id: 37, name: "香川県", shortName: "香川", region: "四国", tile: TilePosition(row: 11, column: 2)),
        Prefecture(id: 38, name: "愛媛県", shortName: "愛媛", region: "四国", tile: TilePosition(row: 12, column: 1)),
        Prefecture(id: 39, name: "高知県", shortName: "高知", region: "四国", tile: TilePosition(row: 13, column: 1)),
        Prefecture(id: 40, name: "福岡県", shortName: "福岡", region: "九州", tile: TilePosition(row: 12, column: 0)),
        Prefecture(id: 41, name: "佐賀県", shortName: "佐賀", region: "九州", tile: TilePosition(row: 13, column: 0)),
        Prefecture(id: 42, name: "長崎県", shortName: "長崎", region: "九州", tile: TilePosition(row: 14, column: 0)),
        Prefecture(id: 43, name: "熊本県", shortName: "熊本", region: "九州", tile: TilePosition(row: 14, column: 1)),
        Prefecture(id: 44, name: "大分県", shortName: "大分", region: "九州", tile: TilePosition(row: 13, column: 2)),
        Prefecture(id: 45, name: "宮崎県", shortName: "宮崎", region: "九州", tile: TilePosition(row: 15, column: 2)),
        Prefecture(id: 46, name: "鹿児島県", shortName: "鹿児", region: "九州", tile: TilePosition(row: 15, column: 1)),
        Prefecture(id: 47, name: "沖縄県", shortName: "沖縄", region: "沖縄", tile: TilePosition(row: 15, column: 0))
    ]

    static let byTile: [TilePosition: Prefecture] = {
        Dictionary(uniqueKeysWithValues: all.map { ($0.tile, $0) })
    }()

    static let regions: [String] = ["北海道", "東北", "関東", "中部", "近畿", "中国", "四国", "九州", "沖縄"]
}
