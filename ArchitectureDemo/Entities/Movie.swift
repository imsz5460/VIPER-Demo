import Foundation

// MARK: - Entity（数据模型）
struct Movie {
    let id: String
    let title: String
    let year: Int
    let rating: Double
    let summary: String

    init(id: String = UUID().uuidString,
         title: String,
         year: Int,
         rating: Double,
         summary: String) {
        self.id = id
        self.title = title
        self.year = year
        self.rating = rating
        self.summary = summary
    }
}

// MARK: - MoviePresentation（展示数据）
struct MoviePresentation {
    enum RatingLevel {
        case high   // >= 9.0
        case medium // 7.0 ~ 9.0
        case low    // < 7.0
    }

    let id: String
    let displayTitle: String       // "肖申克的救赎 (1994)"
    let ratingText: String         // "⭐️ 9.7"
    let ratingLevel: RatingLevel
    let summaryPreview: String

    init(from movie: Movie) {
        self.id = movie.id
        self.displayTitle = "\(movie.title) (\(movie.year))"
        self.ratingText = String(format: "⭐️ %.1f", movie.rating)
        switch movie.rating {
        case 9.0...: self.ratingLevel = .high
        case 7.0..<9.0: self.ratingLevel = .medium
        default: self.ratingLevel = .low
        }
        if movie.summary.count > 80 {
            self.summaryPreview = String(movie.summary.prefix(80)) + "..."
        } else {
            self.summaryPreview = movie.summary
        }
    }
}

// MARK: - Mock Service（模拟数据源）
final class MovieService {
    func fetchMovies(completion: @escaping ([Movie]) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) {
            let movies = [
                Movie(title: "肖申克的救赎", year: 1994, rating: 9.7,
                      summary: "一个银行家因被误判谋杀妻子及其情人而入狱，在肖申克监狱中经历了二十年的牢狱生活后，最终越狱重获自由的故事。"),
                Movie(title: "霸王别姬", year: 1993, rating: 9.6,
                      summary: "段小楼与程蝶衣是从小在梨园行一起长大的师兄弟，两人合演《霸王别姬》名震京师。历经半个世纪的悲欢离合，最终酿成悲剧。"),
                Movie(title: "阿甘正传", year: 1994, rating: 9.5,
                      summary: "阿甘是一个智商只有75的男孩，但他凭借母亲教导的坚韧不拔的精神，创造了一个又一个奇迹。"),
                Movie(title: "泰坦尼克号", year: 1997, rating: 9.4,
                      summary: "1912年泰坦尼克号首航，贫穷画家杰克与贵族少女罗丝在船上相遇并相爱，然而巨轮撞上冰山沉没。"),
                Movie(title: "千与千寻", year: 2001, rating: 9.4,
                      summary: "少女千寻与父母误入神灵世界，父母因贪吃变成了猪。千寻为了拯救父母，在汤屋经历了一段奇妙的冒险。"),
                Movie(title: "美丽人生", year: 1997, rating: 9.5,
                      summary: "犹太青年圭多与多拉相爱并育有一子，二战期间一家被关进集中营。圭多用游戏的方式保护儿子的童心。"),
                Movie(title: "辛德勒的名单", year: 1993, rating: 9.5,
                      summary: "德国商人辛德勒在二战期间，目睹克拉科夫犹太人的惨状后，倾尽所有，拯救了1100多名犹太人的生命。"),
                Movie(title: "盗梦空间", year: 2010, rating: 9.3,
                      summary: "道姆·柯布是一个专门窃取他人梦中秘密的盗梦者。他接受了一个看似不可能的任务——在目标脑海中植入一个想法。"),
                Movie(title: "星际穿越", year: 2014, rating: 9.4,
                      summary: "在地球环境急剧恶化的未来，前NASA宇航员库珀穿越虫洞，为人类寻找新家园，面对时间与空间的终极考验。"),
                Movie(title: "楚门的世界", year: 1998, rating: 9.3,
                      summary: "楚门从出生起就生活在一个巨大的真人秀片场中，他的一切都是被安排好的。当他逐渐发现真相后，决心逃离。"),
            ]
            DispatchQueue.main.async {
                completion(movies)
            }
        }
    }
}
