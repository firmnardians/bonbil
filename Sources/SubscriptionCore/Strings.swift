import Foundation

// All app text. Order: English, Indonesian, Korean, Chinese (Simplified), Japanese.

private func s(_ n: Int) -> String { n == 1 ? "" : "s" }

// MARK: General
public extension Language {
    var add: String { self("Add", "Tambah", "추가", "添加", "追加") }
    var addFirst: String { self("Add your first subscription", "Tambah langganan pertama", "첫 구독 추가하기", "添加第一个订阅", "最初のサブスクを追加") }
    var cancel: String { self("Cancel", "Batal", "취소", "取消", "キャンセル") }
    var save: String { self("Save", "Simpan", "저장", "保存", "保存") }
    var delete: String { self("Delete", "Hapus", "삭제", "删除", "削除") }
    var confirmDelete: String { self("Yes, delete", "Ya, hapus", "네, 삭제할게요", "确认删除", "削除する") }
    var edit: String { self("Edit", "Ubah", "수정", "编辑", "編集") }
    var close: String { self("Close", "Tutup", "닫기", "关闭", "閉じる") }
    var back: String { self("Back", "Kembali", "뒤로", "返回", "戻る") }
    var next: String { self("Continue", "Lanjut", "계속", "继续", "次へ") }
    var undo: String { self("Undo", "Urungkan", "실행 취소", "撤销", "取り消す") }
    var pay: String { self("Pay", "Bayar", "결제하기", "去付款", "支払う") }
    var markPaid: String { self("Mark as paid", "Sudah dibayar", "결제 완료", "标记已付", "支払い済み") }
    var more: String { self("More", "Lainnya", "더 보기", "更多", "その他") }
    var search: String { self("Search", "Cari", "검색", "搜索", "検索") }
    var openApp: String { self("Open Bonbil", "Buka Bonbil", "Bonbil 열기", "打开 Bonbil", "Bonbilを開く") }
    func paidNotice(_ name: String) -> String {
        self("\(name) marked as paid", "\(name) sudah dibayar", "\(name) 결제 완료", "\(name) 已付款", "\(name)を支払い済みにしました")
    }
    var home: String { self("Home", "Beranda", "홈", "主页", "ホーム") }
    var subscriptions: String { self("Subscriptions", "Langganan", "구독", "订阅", "サブスク") }
    var calendar: String { self("Calendar", "Kalender", "캘린더", "日历", "カレンダー") }
    var spending: String { self("Spending", "Pengeluaran", "지출", "支出", "支出") }
    var settings: String { self("Settings", "Pengaturan", "설정", "设置", "設定") }
    var support: String { self("Support Bonbil", "Dukung Bonbil", "Bonbil 응원하기", "支持 Bonbil", "Bonbilを応援") }
    var notificationsOff: String { self("Notifications are off for Bonbil.", "Notifikasi dimatikan untuk Bonbil.", "Bonbil 알림이 꺼져 있어요.", "Bonbil 的通知已关闭。", "Bonbilの通知がオフです。") }
    var turnOn: String { self("Turn on", "Nyalakan", "켜기", "去开启", "オンにする") }
}

// MARK: Spending
public extension Language {
    func per(_ period: Spending.Period) -> String {
        switch period {
        case .month: self("Per month", "Per bulan", "월 단위", "每月", "1か月")
        case .year: self("Per year", "Per tahun", "연 단위", "每年", "1年")
        }
    }
    func average(per period: Spending.Period) -> String {
        switch period {
        case .month: self("Average per month", "Rata-rata per bulan", "월평균", "平均每月", "1か月の平均")
        case .year: self("Average per year", "Rata-rata per tahun", "연평균", "平均每年", "1年の平均")
        }
    }
    func subscriptionCount(_ n: Int) -> String { self("\(n) subscription\(s(n))", "\(n) langganan", "구독 \(n)개", "\(n) 个订阅", "サブスク\(n)件") }
    var mostExpensive: String { self("Most expensive", "Paling mahal", "비싼 순", "按价格从高到低", "高い順") }
    var next6Months: String { self("Bills in the next 6 months", "Tagihan 6 bulan ke depan", "앞으로 6개월 결제 금액", "未来 6 个月的账单", "今後6か月の支払い") }
    func peak(month: String, cause: String) -> String {
        self("\(month) costs the most, because of \(cause)", "\(month) paling besar, karena \(cause)", "\(month)에 가장 많이 나가요. 이유: \(cause)",
             "\(month)最多，因为有 \(cause)", "\(month)が最も多くなります（\(cause)）")
    }
    var sameEveryMonth: String { self("The same every month", "Sama setiap bulan", "매달 같아요", "每个月都一样", "毎月同じ金額です") }
    func showAll(_ n: Int) -> String { self("Show all \(n)", "Tampilkan semua (\(n))", "\(n)개 모두 보기", "显示全部 \(n) 个", "\(n)件すべて表示") }
    var showLess: String { self("Show less", "Tampilkan sedikit", "간단히 보기", "收起", "表示を減らす") }
}

// MARK: Time and bills
public extension Language {
    var today: String { self("Today", "Hari ini", "오늘", "今天", "今日") }
    var tomorrow: String { self("Tomorrow", "Besok", "내일", "明天", "明日") }
    var overdue: String { self("Overdue", "Terlambat", "연체", "已逾期", "期限切れ") }
    var late: String { self("Late", "Telat", "연체", "逾期", "遅延") }
    var next7Days: String { self("Next 7 days", "7 hari ke depan", "앞으로 7일", "未来 7 天", "今後7日間") }
    var later: String { self("Later", "Nanti", "나중에", "以后", "それ以降") }
    var toPayNow: String { self("To pay now", "Perlu dibayar", "지금 결제할 것", "待付款", "今払うもの") }

    func daysLate(_ n: Int) -> String { self("\(n) day\(s(n)) late", "Telat \(n) hari", "\(n)일 지남", "逾期 \(n) 天", "\(n)日超過") }
    func inDays(_ n: Int) -> String { self("In \(n) day\(s(n))", "\(n) hari lagi", "\(n)일 후", "\(n) 天后", "\(n)日後") }
    func bills(_ n: Int) -> String { self("\(n) bill\(s(n))", "\(n) tagihan", "\(n)건", "\(n) 笔", "\(n)件") }

    func dueIn(month: String) -> String { self("Due in \(month)", "Tagihan \(month)", "\(month) 결제", "\(month)账单", "\(month)の支払い") }
    var noBillsThisMonth: String { self("No bills this month", "Tidak ada tagihan bulan ini", "이 달에는 결제할 게 없어요", "本月没有账单", "この月の支払いはありません") }
    var showWholeMonth: String { self("Show the whole month", "Tampilkan sebulan penuh", "한 달 전체 보기", "显示整个月", "1か月分を表示") }

    func unitName(_ unit: Cycle.Unit) -> String {
        switch unit {
        case .day: self("day", "hari", "일", "天", "日")
        case .week: self("week", "minggu", "주", "周", "週")
        case .month: self("month", "bulan", "월", "月", "月")
        case .year: self("year", "tahun", "년", "年", "年")
        }
    }
    func duration(_ n: Int, _ unit: Cycle.Unit) -> String {
        switch unit {
        case .day: self("\(n) day\(s(n))", "\(n) hari", "\(n)일", "\(n) 天", "\(n)日")
        case .week: self("\(n) week\(s(n))", "\(n) minggu", "\(n)주", "\(n) 周", "\(n)週間")
        case .month: self("\(n) month\(s(n))", "\(n) bulan", "\(n)개월", "\(n) 个月", "\(n)か月")
        case .year: self("\(n) year\(s(n))", "\(n) tahun", "\(n)년", "\(n) 年", "\(n)年")
        }
    }

    var noSubscriptions: String { self("No subscriptions yet", "Belum ada langganan", "아직 구독이 없어요", "还没有订阅", "サブスクはまだありません") }
    var nothingDueToday: String { self("Nothing due today", "Tidak ada tagihan hari ini", "오늘은 결제할 게 없어요", "今天没有账单", "今日の支払いはありません") }
    func billsToPay(_ n: Int) -> String { self("\(n) bill\(s(n)) to pay", "\(n) tagihan perlu dibayar", "결제할 항목 \(n)건", "\(n) 笔账单待付", "支払いが\(n)件あります") }

    func greeting(hour: Int, name: String) -> String {
        let hello = switch hour {
        case 4..<11: self("Good morning", "Pagi", "좋은 아침이에요", "早上好", "おはよう")
        case 11: self("Good morning", "Siang", "좋은 아침이에요", "上午好", "こんにちは")
        case 12..<15: self("Good afternoon", "Siang", "안녕하세요", "下午好", "こんにちは")
        case 15..<18: self("Good afternoon", "Sore", "안녕하세요", "下午好", "こんにちは")
        default: self("Good evening", "Malam", "편안한 저녁이에요", "晚上好", "こんばんは")
        }
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return self("\(hello)!", "\(hello)!", "\(hello)!", "\(hello)！", "\(hello)！") }
        return self("\(hello), \(name)!", "\(hello), \(name)!", "\(name)님, \(hello)!", "\(hello)，\(name)！", "\(hello)、\(name)さん！")
    }

    var remarkEmpty: String { self("Let's add your first subscription.", "Yuk, catat langganan pertamamu.", "첫 구독을 추가해 볼까요?", "来添加第一个订阅吧。", "最初のサブスクを追加しましょう。") }
    func remarkLate(_ n: Int) -> String {
        self(n == 1 ? "1 bill is overdue. Let's sort it out." : "\(n) bills are overdue. Let's sort them out.",
             "Ada \(n) tagihan yang terlewat. Yuk, dibereskan.", "기한이 지난 결제가 \(n)건 있어요. 같이 정리해요.",
             "有 \(n) 笔账单已逾期，快处理一下吧。", "期限切れの支払いが\(n)件あります。片付けましょう。")
    }
    func remarkToday(_ n: Int) -> String {
        self(n == 1 ? "1 bill needs paying today." : "\(n) bills need paying today.",
             "Ada \(n) tagihan yang perlu dibayar hari ini.", "오늘 결제할 항목이 \(n)건 있어요.",
             "今天有 \(n) 笔账单要付。", "今日の支払いが\(n)件あります。")
    }
    var remarkCalm: String { self("All good. Nothing to pay today.", "Semua aman. Tidak ada tagihan hari ini.", "모두 괜찮아요. 오늘은 결제할 게 없어요.", "一切正常，今天没有账单。", "すべて順調。今日の支払いはありません。") }
    func upNext(_ name: String, _ date: String) -> String { self("Up next: \(name), \(date)", "Berikutnya: \(name), \(date)", "다음: \(name), \(date)", "下一笔：\(name)，\(date)", "次は\(name)、\(date)") }
    func noMatch(_ q: String) -> String { self("Nothing matches “\(q)”.", "Tidak ada yang cocok dengan “\(q)”.", "“\(q)”에 대한 결과가 없어요.", "没有找到“\(q)”。", "「\(q)」に一致するものはありません。") }
    var trackHere: String { self("Keep track of music, movies, courses and more here.", "Catat langganan musik, film, kursus, dan lainnya di sini.", "음악, 영화, 강의 등 구독을 여기서 관리하세요.", "在这里记录音乐、影视、课程等订阅。", "音楽、映画、講座などのサブスクをここで管理しましょう。") }

    func remindToday(_ name: String) -> String { self("\(name) is due today", "Hari ini bayar \(name)", "\(name) 결제일이 오늘이에요", "\(name) 今天到期", "\(name)の支払いは今日です") }
    func remindTomorrow(_ name: String) -> String { self("\(name) is due tomorrow", "Besok bayar \(name)", "\(name) 결제일이 내일이에요", "\(name) 明天到期", "\(name)の支払いは明日です") }
    func remindInDays(_ name: String, _ n: Int) -> String { self("\(name) is due in \(n) days", "\(name) jatuh tempo \(n) hari lagi", "\(name) 결제일까지 \(n)일 남았어요", "\(name) 将在 \(n) 天后到期", "\(name)の支払いまであと\(n)日") }
}

// MARK: Form
public extension Language {
    var addSubscription: String { self("New subscription", "Langganan baru", "새 구독", "新订阅", "新しいサブスク") }
    var editSubscription: String { self("Edit subscription", "Ubah langganan", "구독 수정", "编辑订阅", "サブスクを編集") }
    var name: String { self("Name", "Nama", "이름", "名称", "名前") }
    var nameHint: String { self("e.g. Music streaming", "mis. Streaming musik", "예: 음악 스트리밍", "例如 音乐会员", "例：音楽配信") }
    var price: String { self("Price", "Harga", "금액", "价格", "金額") }
    func savedAs(_ money: String) -> String { self("Saved as \(money)", "Tercatat sebagai \(money)", "\(money)(으)로 저장돼요", "将保存为 \(money)", "\(money) として保存されます") }
    func priceError(_ example: String) -> String { self("Numbers only, for example \(example)", "Tulis angka saja, misalnya \(example)", "숫자만 입력하세요. 예: \(example)", "请只输入数字，例如 \(example)", "数字だけを入力してください。例：\(example)") }
    var currency: String { self("Currency", "Mata uang", "통화", "货币", "通貨") }
    var currencyNote: String { self("For new subscriptions. Saved prices stay as they are.", "Untuk langganan baru. Harga yang sudah dicatat tidak berubah.", "새 구독에 적용돼요. 저장된 금액은 그대로예요.", "用于新订阅，已保存的价格不会改变。", "新しいサブスクに使います。保存済みの金額は変わりません。") }
    var repeats: String { self("Billed every", "Dibayar setiap", "결제 주기", "付款周期", "支払い周期") }
    var custom: String { self("Custom", "Atur sendiri", "직접 설정", "自定义", "カスタム") }
    var dueDate: String { self("Next due date", "Jatuh tempo berikutnya", "다음 결제일", "下次到期日", "次の支払日") }
    var pickDate: String { self("Pick on calendar", "Pilih di kalender", "달력에서 선택", "在日历中选择", "カレンダーで選ぶ") }
    var previousMonth: String { self("Previous month", "Bulan sebelumnya", "이전 달", "上个月", "前の月") }
    var nextMonth: String { self("Next month", "Bulan berikutnya", "다음 달", "下个月", "次の月") }
    var previousYear: String { self("Previous year", "Tahun sebelumnya", "이전 해", "上一年", "前の年") }
    var nextYear: String { self("Next year", "Tahun berikutnya", "다음 해", "下一年", "次の年") }
    var fewer: String { self("Fewer", "Kurangi", "줄이기", "减少", "減らす") }
    var greater: String { self("More", "Tambah", "늘리기", "增加", "増やす") }
    var payLink: String { self("Payment page", "Halaman pembayaran", "결제 페이지", "付款页面", "支払いページ") }
    var group: String { self("Group", "Grup", "그룹", "分组", "グループ") }
    var groupHint: String { self("e.g. My project", "mis. Proyek saya", "예: 내 프로젝트", "例如 我的项目", "例：自分のプロジェクト") }
    var groupHelp: String {
        self("Only shown inside Bonbil. The menu bar and reminders show just the name.",
             "Hanya terlihat di dalam Bonbil. Menu bar dan pengingat hanya menampilkan namanya.",
             "Bonbil 안에서만 보여요. 메뉴 막대와 알림에는 이름만 표시돼요.",
             "仅在 Bonbil 内显示。菜单栏和提醒只显示名称。",
             "Bonbilの中だけに表示されます。メニューバーと通知には名前だけが出ます。")
    }
    var allGroups: String { self("All", "Semua", "전체", "全部", "すべて") }
    var perGroup: String { self("Per group", "Per grup", "그룹별", "按分组", "グループ別") }
    var noGroup: String { self("No group", "Tanpa grup", "그룹 없음", "未分组", "グループなし") }
    var optional: String { self("optional", "opsional", "선택 사항", "可选", "任意") }
    var linkHint: String { self("Paste the billing page link", "Tempel link halaman tagihan", "결제 페이지 링크 붙여넣기", "粘贴账单页面链接", "請求ページのリンクを貼り付け") }
    var linkError: String { self("Enter a web address, for example https://www.example.com", "Link harus alamat web, misalnya https://www.example.com", "웹 주소를 입력하세요. 예: https://www.example.com", "请输入网址，例如 https://www.example.com", "Webアドレスを入力してください。例：https://www.example.com") }
}

// MARK: Introduction
public extension Language {
    var tagline: String { self("Your subscription buddy", "Teman pengingat langgananmu", "구독을 챙겨 주는 친구", "你的订阅小伙伴", "サブスクを見守る相棒") }
    var helloTitle: String { self("Hi, I'm Bonbil!", "Halo, saya Bonbil!", "안녕하세요, Bonbil이에요!", "你好，我是 Bonbil！", "こんにちは、Bonbilです！") }
    var helloBody: String { self("I'll keep an eye on your bills so nothing slips by. What should I call you?", "Saya bantu ingatkan tagihanmu, supaya tidak ada yang terlewat. Boleh tahu nama panggilanmu?", "결제일을 놓치지 않게 챙겨 드릴게요. 뭐라고 부르면 될까요?", "我会帮你留意账单，一笔都不错过。该怎么称呼你呢？", "支払いを忘れないようにお手伝いします。なんとお呼びすればいいですか？") }
    var nickname: String { self("Nickname", "Nama panggilan", "닉네임", "昵称", "ニックネーム") }
    var niceToMeet: String { self("Nice to meet you!", "Salam kenal!", "반가워요!", "很高兴认识你！", "はじめまして！") }
    func moodsTitle(_ name: String) -> String {
        name.isEmpty ? self("Watch my face", "Lihat wajah saya, ya", "제 표정을 봐 주세요", "看看我的表情", "私の顔を見てください")
            : self("Nice to meet you, \(name)! Watch my face", "Salam kenal, \(name)! Lihat wajah saya, ya", "반가워요, \(name)님! 제 표정을 봐 주세요", "很高兴认识你，\(name)！看看我的表情", "はじめまして、\(name)さん！私の顔を見てください")
    }
    var moodsBody: String { self("One look at me tells you how your bills are doing.", "Dari wajah saya, kamu langsung tahu keadaan tagihanmu.", "제 표정만 봐도 결제 상태를 알 수 있어요.", "看一眼我的表情，就知道账单的情况。", "顔を見れば、支払いの状況がすぐわかります。") }
    var asleep: String { self("Asleep", "Tidur", "쿨쿨", "睡着了", "すやすや") }
    var surprised: String { self("Surprised", "Kaget", "깜짝", "惊讶", "びっくり") }
    var grumpy: String { self("Grumpy", "Kesal", "뾰로통", "生气", "ぷんぷん") }
    var allGood: String { self("All good", "Semua aman", "문제없어요", "一切正常", "問題なし") }
    var dueToday: String { self("Due today", "Bayar hari ini", "오늘 결제", "今天付款", "今日が支払日") }
    var somethingLate: String { self("Something's late", "Ada yang telat", "연체가 있어요", "有逾期账单", "期限切れあり") }
    var gotIt: String { self("Got it", "Mengerti", "알겠어요", "知道了", "わかった") }
    var firstTitle: String { self("Which bill do you tend to forget?", "Apa yang sering lupa dibayar?", "자주 깜빡하는 결제가 있나요?", "哪笔账单最容易忘？", "よく忘れる支払いは？") }
    var firstBody: String { self("Pick one to add. You can also do this later.", "Pilih satu untuk dicatat. Bisa juga nanti.", "하나를 골라 추가해 보세요. 나중에 해도 돼요.", "选一个来添加，也可以以后再说。", "1つ選んで追加しましょう。あとでも大丈夫です。") }
    var addedTitle: String { self("Got it, noted!", "Sip, sudah saya catat!", "좋아요, 적어 뒀어요!", "好的，记下了！", "はい、メモしました！") }
    func addedBody(_ n: Int) -> String { self("\(n) saved so far. Want to add another?", "\(n) langganan tercatat. Mau tambah lagi?", "지금까지 \(n)개 저장했어요. 더 추가할까요?", "已保存 \(n) 个，要再加一个吗？", "\(n)件保存しました。もう1つ追加しますか？") }
    var music: String { self("Music", "Musik", "음악", "音乐", "音楽") }
    var moviesAndTV: String { self("Movies & TV", "Film & serial", "영화·드라마", "影视", "映画・ドラマ") }
    var internet: String { self("Internet", "Internet", "인터넷", "宽带网络", "インターネット") }
    var aiSubscription: String { self("AI subscription", "Langganan AI", "AI 구독", "AI 订阅", "AIサブスク") }
    var onlineCourse: String { self("Online course", "Kursus online", "온라인 강의", "在线课程", "オンライン講座") }
    var other: String { self("Other", "Lainnya", "기타", "其他", "その他") }
    var maybeLater: String { self("Maybe later", "Nanti saja", "나중에 할게요", "以后再说", "あとで") }
    var menuBarTitle: String { self("May I live in your menu bar?", "Boleh saya tinggal di menu bar?", "메뉴 막대에 있어도 될까요?", "我可以住在菜单栏里吗？", "メニューバーに住んでもいいですか？") }
    var menuBarBody: String { self("I'll sit at the top right of your screen and speak up when a bill is due.", "Saya duduk di pojok kanan atas layar, dan memberi tahu saat ada tagihan.", "화면 오른쪽 위에 있다가 결제일이 되면 알려 드릴게요.", "我会待在屏幕右上角，账单到期时提醒你。", "画面の右上にいて、支払日になったらお知らせします。") }
    var letsGo: String { self("Let's go", "Mulai", "시작하기", "开始吧", "はじめる") }
}

// MARK: Settings and support
public extension Language {
    var appearance: String { self("Appearance", "Tampilan", "화면", "外观", "外観") }
    var language: String { self("Language", "Bahasa", "언어", "语言", "言語") }
    var theme: String { self("Theme", "Tema", "테마", "主题", "テーマ") }
    var themeSystem: String { self("Auto", "Otomatis", "자동", "自动", "自動") }
    var themeLight: String { self("Light", "Terang", "라이트", "浅色", "ライト") }
    var themeDark: String { self("Dark", "Gelap", "다크", "深色", "ダーク") }
    var mascotColor: String { self("Bonbil's color", "Warna Bonbil", "Bonbil 색상", "Bonbil 的颜色", "Bonbilの色") }
    var orange: String { self("Orange", "Oranye", "주황", "橙色", "オレンジ") }
    var pink: String { self("Pink", "Pink", "분홍", "粉色", "ピンク") }
    var purple: String { self("Purple", "Ungu", "보라", "紫色", "パープル") }
    var blue: String { self("Blue", "Biru", "파랑", "蓝色", "ブルー") }
    var reminders: String { self("Reminders", "Pengingat", "알림", "提醒", "リマインダー") }
    var sendReminders: String { self("Send reminders", "Kirim pengingat", "알림 보내기", "发送提醒", "リマインダーを送る") }
    var remindMe: String { self("Remind me", "Ingatkan saya", "알림 시점", "提醒时间", "知らせるタイミング") }
    var dueDay: String { self("Due day", "Hari H", "당일", "当天", "当日") }
    func daysBefore(_ n: Int) -> String { self("\(n) day\(s(n)) before", "\(n) hari sebelumnya", "\(n)일 전", "提前 \(n) 天", "\(n)日前") }
    func daysBeforeShort(_ n: Int) -> String { self("\(n)d before", "H-\(n)", "\(n)일 전", "\(n) 天前", "\(n)日前") }
    var time: String { self("Time", "Jam", "시간", "时间", "時刻") }
    func hour(_ h: Int) -> String { String(format: self("%02d:00", "%02d.00", "%02d:00", "%02d:00", "%02d:00"), h) }
    var pickOneDay: String { self("Pick at least one day to get reminders.", "Pilih minimal satu hari supaya pengingat terkirim.", "알림을 받으려면 하루 이상 선택하세요.", "请至少选择一天，才能收到提醒。", "通知を受け取るには1日以上選んでください。") }
    var menuBar: String { self("Menu bar", "Menu bar", "메뉴 막대", "菜单栏", "メニューバー") }
    var showInMenuBar: String { self("Show in the menu bar", "Tampil di menu bar", "메뉴 막대에 표시", "显示在菜单栏", "メニューバーに表示") }
    var menuBarText: String { self("Text", "Isi teks", "표시 내용", "显示内容", "表示内容") }
    var textFull: String { self("Today and next", "Hari ini dan berikutnya", "오늘과 다음 결제", "今天和下一笔", "今日と次の支払い") }
    var textToday: String { self("Today only", "Hari ini saja", "오늘만", "仅今天", "今日のみ") }
    var textTomorrow: String { self("Tomorrow only", "Besok saja", "내일만", "仅明天", "明日のみ") }
    var textNone: String { self("Just Bonbil", "Bonbil saja", "Bonbil만", "仅 Bonbil", "Bonbilだけ") }
    var openAtLogin: String { self("Open at login", "Buka saat login", "로그인 시 열기", "登录时打开", "ログイン時に開く") }
    var loginBlocked: String { self("Remove the old Bonbil first", "Hapus Bonbil yang lama dulu", "이전 Bonbil을 먼저 삭제하세요", "请先移除旧的 Bonbil", "先に古いBonbilを削除してください") }
    var loginBlockedHelp: String {
        self("Your Mac still remembers another copy. Select Bonbil in the login list, click −, then turn this on again.",
             "Mac masih mengingat salinan lain. Pilih Bonbil di daftar login, klik −, lalu nyalakan lagi di sini.",
             "Mac이 다른 Bonbil을 기억하고 있어요. 로그인 항목에서 Bonbil을 선택하고 −를 클릭한 다음 다시 켜 주세요.",
             "这台 Mac 还记着另一个 Bonbil。请在登录项中选择 Bonbil，点按 −，然后重新打开此选项。",
             "Macが別のBonbilを記憶しています。ログイン項目でBonbilを選んで「−」をクリックし、もう一度オンにしてください。")
    }
    var openList: String { self("Open list", "Buka daftar", "목록 열기", "打开列表", "一覧を開く") }
    func whatsNewTitle(_ v: String) -> String { self("New in Bonbil \(v)", "Yang baru di Bonbil \(v)", "Bonbil \(v)의 새로운 점", "Bonbil \(v) 的新内容", "Bonbil \(v)の新機能") }
    /// Shown once after an update. Add the changes that people notice for each release. A version without any shows nothing.
    func whatsNew(in version: String) -> [Change] {
        switch version {
        case "1.2.0": [
            Change(icon: "arrow.down.circle.fill",
                   title: self("Update in one click", "Perbarui dengan sekali klik", "클릭 한 번으로 업데이트", "一键更新", "ワンクリックでアップデート"),
                   detail: self("Bonbil finds and downloads new versions. You only click Install.",
                                "Bonbil mencari dan mengunduh versi baru. Kamu tinggal klik Pasang.",
                                "Bonbil이 새 버전을 찾아 다운로드해요. 설치만 클릭하면 돼요.",
                                "Bonbil 会查找并下载新版本，你只需点按“安装”。",
                                "Bonbilが新しいバージョンを見つけてダウンロードします。あとは「インストール」をクリックするだけです。")),
            Change(icon: "sparkles",
                   title: self("News after every update", "Kabar setelah tiap pembaruan", "업데이트 후 새 소식", "每次更新后的新消息", "アップデート後のお知らせ"),
                   detail: self("What changed is shown here once, in your language.",
                                "Perubahannya ditampilkan sekali di sini, dalam bahasamu.",
                                "달라진 점을 여기에서 한 번, 내 언어로 보여 줘요.",
                                "这里会用你的语言显示一次更新内容。",
                                "変更点をここで一度だけ、お使いの言語でお知らせします。")),
        ]
        case "1.3.0": [
            Change(icon: "chart.bar.fill",
                   title: self("See what you spend", "Lihat pengeluaranmu", "지출을 한눈에", "支出一目了然", "支出がひと目でわかる"),
                   detail: self("The new Spending page shows your average, the most expensive subscriptions and the next 6 months.",
                                "Halaman Pengeluaran menampilkan rata-rata, langganan termahal, dan 6 bulan ke depan.",
                                "새 지출 페이지에서 평균 금액, 비싼 구독, 앞으로 6개월의 결제를 볼 수 있어요.",
                                "新的“支出”页面会显示平均支出、最贵的订阅和未来 6 个月的账单。",
                                "新しい「支出」ページで、平均額、高いサブスク、今後6か月の支払いを確認できます。")),
            Change(icon: "square.grid.2x2.fill",
                   title: self("Tidier lists", "Daftar lebih rapi", "더 깔끔한 목록", "列表更整洁", "一覧がすっきり"),
                   detail: self("Subscriptions are now cards that fit any window size.",
                                "Langganan kini berupa kartu yang pas di jendela ukuran apa pun.",
                                "구독이 창 크기에 맞는 카드로 표시돼요.",
                                "订阅现在以卡片显示，适应任何窗口大小。",
                                "サブスクが、ウインドウの大きさに合わせたカードで表示されます。")),
        ]
        case "1.4.0": [
            Change(icon: "folder.fill",
                   title: self("Groups, if you need them", "Grup, kalau kamu perlu", "필요할 때 쓰는 그룹", "按需使用的分组", "必要なときのグループ"),
                   detail: self("Put the subscriptions of one project in a group, list them together and see what they cost.",
                                "Masukkan langganan satu proyek ke dalam grup, lihat bersama, dan ketahui total biayanya.",
                                "한 프로젝트의 구독을 그룹으로 묶어 함께 보고 비용도 확인해요.",
                                "把同一项目的订阅放进一个分组，一起查看并了解费用。",
                                "同じプロジェクトのサブスクをグループにまとめて、一覧と費用を確認できます。")),
            Change(icon: "eye.slash.fill",
                   title: self("Groups stay private", "Grup tetap pribadi", "그룹은 나만 볼 수 있어요", "分组只有你能看到", "グループは自分だけに"),
                   detail: self("The menu bar and reminders show just the name, never the group.",
                                "Menu bar dan pengingat hanya menampilkan namanya, tanpa nama grup.",
                                "메뉴 막대와 알림에는 이름만 나오고 그룹은 표시되지 않아요.",
                                "菜单栏和提醒只显示名称，不会显示分组。",
                                "メニューバーと通知には名前だけが表示され、グループは表示されません。")),
        ]
        case "1.4.1": [
            Change(icon: "sunrise.fill",
                   title: self("See tomorrow in the menu bar", "Lihat besok di menu bar", "메뉴 막대에서 내일 확인", "在菜单栏查看明天", "メニューバーで明日を確認"),
                   detail: self("Choose Tomorrow only in Settings to see how many bills are due the next day.",
                                "Pilih Besok saja di Pengaturan untuk melihat jumlah tagihan keesokan harinya.",
                                "설정에서 ‘내일만’을 선택하면 다음 날 결제 건수가 보여요.",
                                "在设置中选择“仅明天”，即可看到第二天有几笔账单。",
                                "設定で「明日のみ」を選ぶと、翌日の支払い件数が表示されます。")),
        ]
        case "1.4.2": [
            Change(icon: "bell.badge.fill",
                   title: self("No more outdated reminders", "Tidak ada lagi pengingat usang", "지난 알림이 더는 오지 않아요", "不再收到过时的提醒", "古いリマインダーが届かなくなりました"),
                   detail: self("From now on, reminders of deleted or changed subscriptions no longer return after an update. A few old ones may still appear until their date has passed.",
                                "Mulai sekarang, pengingat langganan yang dihapus atau diubah tidak muncul lagi setelah pembaruan. Beberapa pengingat lama mungkin masih muncul sampai tanggalnya lewat.",
                                "이제 업데이트 후에도 삭제하거나 변경한 구독의 알림이 다시 나타나지 않아요. 예전 알림 몇 개는 날짜가 지날 때까지 나타날 수 있어요.",
                                "从现在起，更新后不会再出现已删除或已更改订阅的提醒。少数旧提醒可能会在日期过去之前继续出现。",
                                "今後は、削除または変更したサブスクのリマインダーがアップデート後に再び届くことはありません。以前のものは、日付が過ぎるまで届くことがあります。")),
        ]
        case "1.4.3": [
            Change(icon: "cup.and.saucer.fill",
                   title: self("Buy Bonbil a coffee", "Traktir Bonbil kopi", "Bonbil에게 커피 한 잔", "请 Bonbil 喝杯咖啡", "Bonbilにコーヒーを"),
                   detail: self("Only if you want to: the button is on the Support Bonbil page. Bonbil stays free.",
                                "Kalau kamu mau saja, tombolnya ada di halaman Dukung Bonbil. Bonbil tetap gratis.",
                                "원하실 때만요. 버튼은 ‘Bonbil 응원하기’ 페이지에 있어요. Bonbil은 계속 무료예요.",
                                "完全自愿：按钮在“支持 Bonbil”页面。Bonbil 依然免费。",
                                "お気持ちがあれば、「Bonbilを応援」ページのボタンからどうぞ。Bonbilはこれからも無料です。")),
        ]
        default: []
        }
    }
    var updates: String { self("Updates", "Pembaruan", "업데이트", "更新", "アップデート") }
    var updateAutomatically: String { self("Look for new versions", "Cari versi baru", "새 버전 자동 확인", "自动查找新版本", "新しいバージョンを自動で確認") }
    var updateNote: String {
        self("Bonbil checks every day and downloads new versions for you. Your subscriptions stay on this Mac.",
             "Bonbil memeriksa setiap hari dan mengunduhnya untukmu. Data langgananmu tetap di Mac ini.",
             "매일 확인하고 새 버전을 미리 다운로드해요. 구독 정보는 이 Mac에만 저장돼요.",
             "Bonbil 每天检查，并为你下载新版本。你的订阅数据只保存在这台 Mac 上。",
             "毎日確認し、新しいバージョンをダウンロードします。サブスクの情報はこのMacにだけ保存されます。")
    }
    func updateReady(_ v: String) -> String { self("Bonbil \(v) is ready to install", "Bonbil \(v) siap dipasang", "Bonbil \(v) 설치 준비가 됐어요", "Bonbil \(v) 可以安装了", "Bonbil \(v)をインストールできます") }
    var install: String { self("Install", "Pasang", "설치", "安装", "インストール") }
    var checkNow: String { self("Check now", "Periksa", "지금 확인", "立即检查", "今すぐ確認") }
    var checkForUpdates: String { self("Check for Updates…", "Periksa Pembaruan…", "업데이트 확인…", "检查更新…", "アップデートを確認…") }
    var checking: String { self("Checking…", "Memeriksa…", "확인 중…", "正在检查…", "確認中…") }
    var upToDate: String { self("You have the newest version", "Ini versi terbaru", "최신 버전이에요", "已是最新版本", "最新バージョンです") }
    func downloading(_ percent: Int) -> String { self("Downloading… \(percent)%", "Mengunduh… \(percent)%", "다운로드 중… \(percent)%", "正在下载… \(percent)%", "ダウンロード中… \(percent)%") }
    var installing: String { self("Installing. Bonbil opens again in a moment.", "Sedang dipasang. Bonbil akan terbuka sendiri sesaat lagi.", "설치 중이에요. 곧 Bonbil이 다시 열려요.", "正在安装，Bonbil 马上会重新打开。", "インストール中です。まもなくBonbilが開き直します。") }
    var checkFailed: String { self("Could not check. Is the internet on?", "Gagal memeriksa. Apakah internet menyala?", "확인하지 못했어요. 인터넷을 확인해 주세요.", "检查失败，请确认网络连接。", "確認できませんでした。インターネット接続を確かめてください。") }
    var installFailed: String {
        self("Could not install. Move Bonbil to the Applications folder, then try again.",
             "Gagal dipasang. Pindahkan Bonbil ke folder Aplikasi, lalu coba lagi.",
             "설치하지 못했어요. Bonbil을 응용 프로그램 폴더로 옮긴 뒤 다시 시도해 주세요.",
             "安装失败。请将 Bonbil 移到“应用程序”文件夹后重试。",
             "インストールできませんでした。Bonbilをアプリケーションフォルダに移してから、もう一度お試しください。")
    }
    var data: String { self("Data", "Data", "데이터", "数据", "データ") }
    var dataHereTitle: String { self("Saved only on this Mac", "Tersimpan hanya di Mac ini", "이 Mac에만 저장돼요", "只保存在这台 Mac 上", "このMacだけに保存") }
    var dataHere: String {
        self("Bonbil has no account and no server, and never sends your data anywhere.",
             "Bonbil tidak punya akun atau server, dan tidak pernah mengirim datamu ke mana pun.",
             "Bonbil에는 계정도 서버도 없고, 데이터를 어디로도 보내지 않아요.",
             "Bonbil 没有账号，也没有服务器，绝不会把你的数据发送到任何地方。",
             "Bonbilにはアカウントもサーバーもなく、データをどこにも送信しません。")
    }
    var dataDeleteTitle: String { self("If you delete the app", "Kalau aplikasi dihapus", "앱을 삭제하면", "如果删除应用", "アプリを削除した場合") }
    var dataDelete: String {
        self("Your data is not lost. It stays on this Mac and comes back when you install Bonbil again.",
             "Data tidak hilang. Data tetap ada di Mac ini, dan muncul lagi saat Bonbil dipasang kembali.",
             "데이터는 사라지지 않아요. 이 Mac에 남아 있다가 Bonbil을 다시 설치하면 돌아와요.",
             "数据不会丢失。它仍保存在这台 Mac 上，重新安装 Bonbil 后就会恢复。",
             "データは消えません。このMacに残り、Bonbilを入れ直すと元に戻ります。")
    }
    var dataLossTitle: String { self("When data can be lost", "Kapan data bisa hilang", "데이터가 사라질 수 있는 경우", "什么情况下数据会丢失", "データが消える場合") }
    var dataLoss: String {
        self("If this Mac is erased, breaks or is replaced, or if a cleanup app removes Bonbil's files. Export a backup and keep it somewhere else, such as a USB drive.",
             "Kalau Mac ini direset, rusak, atau diganti, atau kalau aplikasi pembersih menghapus file Bonbil. Ekspor cadangan dan simpan di tempat lain, misalnya flashdisk.",
             "이 Mac을 초기화하거나, 고장 나거나, 바꾸는 경우, 또는 정리 앱이 Bonbil 파일을 지우는 경우예요. 백업을 내보내 USB 같은 다른 곳에 보관하세요.",
             "这台 Mac 被抹掉、损坏或更换时，或者清理软件删除了 Bonbil 的文件时。请导出备份，并保存到 U 盘等其他地方。",
             "このMacを初期化・故障・買い替えした場合や、クリーナーアプリがBonbilのファイルを削除した場合です。バックアップを書き出し、USBメモリなど別の場所に保管してください。")
    }
    var backup: String { self("Backup", "Cadangan", "백업", "备份", "バックアップ") }
    var export: String { self("Export", "Ekspor", "내보내기", "导出", "書き出す") }
    var importFile: String { self("Import", "Impor", "가져오기", "导入", "読み込む") }
    var introduction: String { self("Bonbil's introduction", "Perkenalan Bonbil", "Bonbil 소개", "Bonbil 的自我介绍", "Bonbilの自己紹介") }
    var replay: String { self("Replay", "Putar ulang", "다시 보기", "重新播放", "もう一度見る") }
    var version: String { self("Version", "Versi", "버전", "版本", "バージョン") }
    var replaceTitle: String { self("Replace all subscriptions?", "Ganti semua langganan?", "모든 구독을 바꿀까요?", "要替换所有订阅吗？", "すべてのサブスクを置き換えますか？") }
    func replaceBody(_ old: Int, _ new: Int) -> String {
        self("Your \(old) current subscriptions will be replaced by \(new) from the backup. A copy of the old data is kept.", "\(old) langganan sekarang diganti dengan \(new) dari cadangan. Data lama tetap disimpan sebagai salinan.", "현재 구독 \(old)개를 백업의 \(new)개로 바꿔요. 이전 데이터는 사본으로 보관돼요.", "当前的 \(old) 个订阅将被备份中的 \(new) 个替换。旧数据会保留一份副本。", "現在の\(old)件を、バックアップの\(new)件に置き換えます。以前のデータはコピーとして残ります。")
    }
    var replace: String { self("Replace", "Ganti", "바꾸기", "替换", "置き換える") }
    var didNotWork: String { self("That didn't work", "Tidak berhasil", "잘 안 됐어요", "操作未成功", "うまくいきませんでした") }
    func unreadable(_ file: String) -> String { self("Your saved data could not be read. A copy was kept as \(file).", "Data lama tidak terbaca. Salinannya disimpan sebagai \(file).", "저장된 데이터를 읽을 수 없어요. 사본을 \(file)(으)로 보관했어요.", "无法读取已保存的数据，副本已保存为 \(file)。", "保存データを読み込めませんでした。コピーを\(file)として残しました。") }
    func saveFailed(_ e: String) -> String { self("Could not save: \(e)", "Gagal menyimpan: \(e)", "저장하지 못했어요: \(e)", "保存失败：\(e)", "保存できませんでした：\(e)") }
    var invalidBackup: String { self("This file is not a valid Bonbil backup.", "File ini bukan cadangan Bonbil yang valid.", "올바른 Bonbil 백업 파일이 아니에요.", "这不是有效的 Bonbil 备份文件。", "このファイルは有効なBonbilのバックアップではありません。") }

    var supportBody: String { self("Bonbil is free to use. If it helps you, please support its maker.", "Bonbil gratis dipakai. Kalau kamu terbantu, dukung pembuatnya, ya.", "Bonbil은 무료예요. 도움이 되었다면 만든 사람을 응원해 주세요.", "Bonbil 可免费使用。如果它帮到了你，请支持一下作者。", "Bonbilは無料で使えます。役に立ったら、作者を応援してください。") }
    var buyCoffee: String { self("Buy a coffee", "Traktir kopi", "커피 한 잔 사 주기", "请喝杯咖啡", "コーヒーをおごる") }
    var starOnGitHub: String { self("Star on GitHub", "Beri bintang di GitHub", "GitHub에서 별 주기", "在 GitHub 上加星", "GitHubでスターを付ける") }
    var share: String { self("Share with a friend", "Bagikan ke teman", "친구에게 공유", "分享给朋友", "友だちに教える") }
    var feedback: String { self("Report a bug or suggest a feature", "Laporkan bug atau usul fitur", "버그 신고 또는 기능 제안", "报告问题或提出建议", "不具合の報告・機能の提案") }
    var shareText: String { self("I'm using Bonbil, a cute subscription reminder for the Mac menu bar.", "Aku pakai Bonbil, pengingat langganan yang lucu di menu bar Mac.", "Mac 메뉴 막대에서 구독을 챙겨 주는 귀여운 앱 Bonbil을 쓰고 있어요.", "我在用 Bonbil，一个住在 Mac 菜单栏里的可爱订阅提醒。", "Macのメニューバーに住むかわいいサブスク通知アプリ、Bonbilを使っています。") }

    // App menus
    var about: String { self("About Bonbil", "Tentang Bonbil", "Bonbil에 관하여", "关于 Bonbil", "Bonbilについて") }
    var hide: String { self("Hide Bonbil", "Sembunyikan Bonbil", "Bonbil 가리기", "隐藏 Bonbil", "Bonbilを隠す") }
    var quit: String { self("Quit Bonbil", "Tutup Bonbil", "Bonbil 종료", "退出 Bonbil", "Bonbilを終了") }
    var redo: String { self("Redo", "Ulangi", "실행 복귀", "重做", "やり直す") }
    var cut: String { self("Cut", "Potong", "잘라내기", "剪切", "カット") }
    var copy: String { self("Copy", "Salin", "복사", "拷贝", "コピー") }
    var paste: String { self("Paste", "Tempel", "붙여넣기", "粘贴", "ペースト") }
    var selectAll: String { self("Select All", "Pilih Semua", "전체 선택", "全选", "すべてを選択") }
    var window: String { self("Window", "Jendela", "윈도우", "窗口", "ウインドウ") }
    var minimize: String { self("Minimize", "Kecilkan", "최소화", "最小化", "しまう") }
}

/// One change in a new version of Bonbil.
public struct Change: Equatable, Sendable {
    public let icon, title, detail: String
}
