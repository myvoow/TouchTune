/// Every text of the app. The compiler refuses a text that lacks one of the four languages.
enum Strings {
    static var nothingPlaying: String { pick("Rien en lecture", "Nothing playing", "没有正在播放的内容", "Ничего не воспроизводится") }
    static var show: String { pick("Afficher sur la Touch Bar", "Show on the Touch Bar", "在触控栏上显示", "Показать на Touch Bar") }
    static var barColor: String { pick("Couleur de la barre", "Bar color", "进度条颜色", "Цвет полосы") }
    static var coverColor: String { pick("Couleurs de la pochette", "Cover colors", "封面颜色", "Цвета обложки") }
    static var otherColor: String { pick("Autre couleur…", "Other color…", "其他颜色…", "Другой цвет…") }
    static var language: String { pick("Langue", "Language", "语言", "Язык") }
    static var automatic: String { pick("Automatique", "Automatic", "自动", "Автоматически") }
    static var login: String { pick("Ouvrir à la connexion", "Open at login", "登录时打开", "Открывать при входе") }
    static var quit: String { pick("Quitter TouchTune", "Quit TouchTune", "退出 TouchTune", "Завершить TouchTune") }

    static var open: String { pick("Ouvrir TouchTune", "Open TouchTune", "打开 TouchTune", "Открыть TouchTune") }
    static var previous: String { pick("Morceau précédent", "Previous song", "上一首", "Предыдущая песня") }
    static var play: String { pick("Lecture", "Play", "播放", "Воспроизвести") }
    static var pause: String { pick("Pause", "Pause", "暂停", "Пауза") }
    static var next: String { pick("Morceau suivant", "Next song", "下一首", "Следующая песня") }

    static var pink: String { pick("Rose", "Pink", "粉色", "Розовый") }
    static var red: String { pick("Rouge", "Red", "红色", "Красный") }
    static var orange: String { pick("Orange", "Orange", "橙色", "Оранжевый") }
    static var yellow: String { pick("Jaune", "Yellow", "黄色", "Жёлтый") }
    static var green: String { pick("Vert", "Green", "绿色", "Зелёный") }
    static var blue: String { pick("Bleu", "Blue", "蓝色", "Синий") }
    static var purple: String { pick("Violet", "Purple", "紫色", "Фиолетовый") }
    static var white: String { pick("Blanc", "White", "白色", "Белый") }

    static var unavailable: String {
        pick("TouchTune ne peut pas utiliser la Touch Bar", "TouchTune cannot use the Touch Bar",
             "TouchTune 无法使用触控栏", "TouchTune не может использовать Touch Bar")
    }
    static var unavailableDetail: String {
        pick("Cette version de macOS n'a plus les fonctions dont TouchTune a besoin.",
             "This version of macOS no longer has the functions TouchTune needs.",
             "此版本的 macOS 不再提供 TouchTune 所需的功能。",
             "В этой версии macOS больше нет функций, необходимых TouchTune.")
    }

    private static func pick(_ fr: String, _ en: String, _ zh: String, _ ru: String) -> String {
        switch Settings.language ?? .automatic() {
        case .fr: fr
        case .en: en
        case .zh: zh
        case .ru: ru
        }
    }
}
