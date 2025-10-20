//
//  LanguageService.swift
//  CatNative
//
//  Created by Ege Erdil on 13.10.2025.
//

import Foundation

enum Language: String, CaseIterable {
    case turkish = "tr"
    case english = "en"
    case spanish = "es"
    case chinese = "zh"
    
    var displayName: String {
        switch self {
        case .turkish: return "Türkçe"
        case .english: return "English"
        case .spanish: return "Español"
        case .chinese: return "中文"
        }
    }
    
    var flag: String {
        switch self {
        case .turkish: return "🇹🇷"
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .chinese: return "🇨🇳"
        }
    }
}

class LanguageService: ObservableObject {
    @Published var currentLanguage: Language = .turkish
    
    private let userDefaults = UserDefaults.standard
    private let languageKey = "selected_language"
    
    init() {
        loadLanguage()
    }
    
    func setLanguage(_ language: Language) {
        currentLanguage = language
        userDefaults.set(language.rawValue, forKey: languageKey)
    }
    
    private func loadLanguage() {
        if let savedLanguage = userDefaults.string(forKey: languageKey),
           let language = Language(rawValue: savedLanguage) {
            currentLanguage = language
        }
    }
    
    func translate(_ key: String) -> String {
        let translations: [String: [Language: String]] = [
            "cat_translator_onboarding_desc": [
                .turkish: "Kedinizin miyavlarını yapay zeka ile anlama. 10 saniyelik kayıtla anında yorum ve öneri alın.",
                .english: "Understand your cat's meows with AI. Record 10 seconds and get instant insights and tips.",
                .spanish: "Entiende los maullidos de tu gato con IA. Graba 10 segundos y obtén ideas y consejos al instante.",
                .chinese: "用AI理解你的猫咪喵叫。录制10秒即可获得即时见解与建议。"
            ],
            "cat_mood_camera_onboarding_desc": [
                .turkish: "Poz ve yüz ifadelerinden ruh halini analiz edin. Fotoğraf çekin, rahatlık düzeyi ve öneriler alın.",
                .english: "Analyze mood from pose and facial cues. Take a photo to get comfort level and guidance.",
                .spanish: "Analiza el estado de ánimo por la postura y las expresiones. Toma una foto para ver su confort y recomendaciones.",
                .chinese: "通过姿势与表情分析情绪。拍照即可获取舒适度与建议。"
            ],
            "health_tracker": [
                .turkish: "Sağlık Takipçisi",
                .english: "Health Tracker",
                .spanish: "Rastreador de Salud",
                .chinese: "健康追踪器"
            ],
            "select_cat": [
                .turkish: "Kedi Seç",
                .english: "Select Cat",
                .spanish: "Seleccionar Gato",
                .chinese: "选择猫咪"
            ],
            "no_cat_selected": [
                .turkish: "Kedi seçilmedi",
                .english: "No cat selected",
                .spanish: "No se seleccionó gato",
                .chinese: "未选择猫咪"
            ],
            "food_amount": [
                .turkish: "Mama Miktarı (gram)",
                .english: "Food Amount (grams)",
                .spanish: "Cantidad de Comida (gramos)",
                .chinese: "食物量（克）"
            ],
            "toilet_visits": [
                .turkish: "Tuvalet Ziyaretleri",
                .english: "Toilet Visits",
                .spanish: "Visitas al Baño",
                .chinese: "如厕次数"
            ],
            "weight": [
                .turkish: "Kilo (gram)",
                .english: "Weight (grams)",
                .spanish: "Peso (gramos)",
                .chinese: "体重（克）"
            ],
            "mood": [
                .turkish: "Ruh Hali",
                .english: "Mood",
                .spanish: "Estado de Ánimo",
                .chinese: "心情"
            ],
            "save": [
                .turkish: "Kaydet",
                .english: "Save",
                .spanish: "Guardar",
                .chinese: "保存"
            ],
            "edit": [
                .turkish: "Düzenle",
                .english: "Edit",
                .spanish: "Editar",
                .chinese: "编辑"
            ],
            "delete": [
                .turkish: "Sil",
                .english: "Delete",
                .spanish: "Eliminar",
                .chinese: "删除"
            ],
            "cancel": [
                .turkish: "İptal",
                .english: "Cancel",
                .spanish: "Cancelar",
                .chinese: "取消"
            ],
            "loading": [
                .turkish: "Yükleniyor...",
                .english: "Loading...",
                .spanish: "Cargando...",
                .chinese: "加载中..."
            ],
            "cat_translator": [
                .turkish: "Kedi Çevirici",
                .english: "Cat Translator",
                .spanish: "Traductor de Gatos",
                .chinese: "猫咪翻译器"
            ],
            "cat_translator_heading": [
                .turkish: "🎤 Kedi Çevirici",
                .english: "🎤 Cat Translator",
                .spanish: "🎤 Traductor de Gatos",
                .chinese: "🎤 猫咪翻译器"
            ],
            "listen_real_meow": [
                .turkish: "Gerçek Miyavlamayı Dinle",
                .english: "Listen to Real Meow",
                .spanish: "Escuchar Maullido Real",
                .chinese: "听真实的喵叫"
            ],
            "cat_mood_camera_heading": [
                .turkish: "📸 Kedi Ruh Hali Kamerası",
                .english: "📸 Cat Mood Camera",
                .spanish: "📸 Cámara de Estado de Ánimo de Gatos",
                .chinese: "📸 猫咪心情相机"
            ],
            "health_tracker_heading": [
                .turkish: "🏥 Sağlık Takipçisi",
                .english: "🏥 Health Tracker",
                .spanish: "🏥 Rastreador de Salud",
                .chinese: "🏥 健康追踪器"
            ],
            "pose_mood": [
                .turkish: "Poz & Ruh Hali",
                .english: "Pose & Mood",
                .spanish: "Pose y Estado de Ánimo",
                .chinese: "姿势和情绪"
            ],
            "profile": [
                .turkish: "Profil",
                .english: "Profile",
                .spanish: "Perfil",
                .chinese: "个人资料"
            ],
            "subscription": [
                .turkish: "Premium Abonelik",
                .english: "Premium Subscription",
                .spanish: "Suscripción Premium",
                .chinese: "高级订阅"
            ],
            "screen_description": [
                .turkish: "Kedinizin görünümünü analiz edin ve ne hissettiğini anlayın! Kedilerin pozları, yüz ifadeleri ve vücut dili onların ruh hallerini ve ihtiyaçlarını gösterir.",
                .english: "Analyze your cat's appearance and understand how they feel! Cat poses, facial expressions, and body language reveal their moods and needs.",
                .spanish: "¡Analiza la apariencia de tu gato y entiende cómo se siente! Las poses, expresiones faciales y lenguaje corporal de los gatos revelan sus estados de ánimo y necesidades.",
                .chinese: "分析你的猫的外观，了解它们的感受！猫的姿势、面部表情和肢体语言揭示了它们的心情和需求。"
            ],
            "camera_permission_required": [
                .turkish: "Kamera izni gereklidir.",
                .english: "Camera permission is required.",
                .spanish: "Se requiere permiso de cámara.",
                .chinese: "需要相机权限。"
            ],
            "grant_permission": [
                .turkish: "İzin Ver",
                .english: "Grant Permission",
                .spanish: "Conceder Permiso",
                .chinese: "授予权限"
            ],
            "take_photo": [
                .turkish: "Fotoğraf Çek",
                .english: "Take Photo",
                .spanish: "Tomar Foto",
                .chinese: "拍照"
            ],
            "what_is_cat_mood": [
                .turkish: "Kedinin modu ne?",
                .english: "What is the cat's mood?",
                .spanish: "¿Cuál es el estado de ánimo del gato?",
                .chinese: "猫的情绪如何？"
            ],
            "what_does_cat_want": [
                .turkish: "Kedi ne istiyor olabilir?",
                .english: "What might the cat want?",
                .spanish: "¿Qué podría querer el gato?",
                .chinese: "猫可能想要什么？"
            ],
            "what_breed_cat": [
                .turkish: "Kedime ne oluyor?",
                .english: "What happens to my cat?",
                .spanish: "¿Qué le pasa a mi gato?",
                .chinese: "我的猫怎么了？"
            ],
            "remaining_usage": [
                .turkish: "Kalan kullanım:",
                .english: "Remaining usage:",
                .spanish: "Uso restante:",
                .chinese: "剩余使用次数："
            ],
            "next_reset": [
                .turkish: "Kalan süre:",
                .english: "Time remaining:",
                .spanish: "Tiempo restante:",
                .chinese: "剩余时间："
            ],
            "analysis_result": [
                .turkish: "Analiz Sonucu",
                .english: "Analysis Result",
                .spanish: "Resultado del Análisis",
                .chinese: "分析结果"
            ],
            "ai_analyzing": [
                .turkish: "AI kedinin miyavını analiz ediyor...",
                .english: "AI is analyzing the cat's meow...",
                .spanish: "IA está analizando el maullido del gato...",
                .chinese: "AI正在分析猫的喵喵声..."
            ],
            "what_cat_saying": [
                .turkish: "Kedin ne söylüyor olabilir:",
                .english: "What your cat might be saying:",
                .spanish: "Lo que tu gato podría estar diciendo:",
                .chinese: "你的猫可能在说什么："
            ],
            "educational_info": [
                .turkish: "Eğitici Bilgi",
                .english: "Educational Information",
                .spanish: "Información Educativa",
                .chinese: "教育信息"
            ],
            "educational_desc": [
                .turkish: "Kedi miyavlarını anlamak, kedi arkadaşınızla daha iyi iletişim kurmanıza yardımcı olur.",
                .english: "Understanding cat meows helps you better communicate with your feline friend.",
                .spanish: "Entender los maullidos de los gatos te ayuda a comunicarte mejor con tu amigo felino.",
                .chinese: "理解猫的喵喵叫有助于你更好地与你的猫朋友交流。"
            ],
            "tips_title": [
                .turkish: "Kedinizi Anlamak İçin İpuçları:",
                .english: "Tips for Understanding Your Cat:",
                .spanish: "Consejos para Entender a tu Gato:",
                .chinese: "理解你的猫的提示："
            ],
            "tip_1": [
                .turkish: "Miyavların tonuna ve sesine dikkat edin",
                .english: "Pay attention to the tone and volume of meows",
                .spanish: "Presta atención al tono y volumen de los maullidos",
                .chinese: "注意喵喵叫的音调和音量"
            ],
            "tip_2": [
                .turkish: "Bağlamı ve zamanlamayı göz önünde bulundurun",
                .english: "Consider the context and timing",
                .spanish: "Considera el contexto y el momento",
                .chinese: "考虑背景和时间"
            ],
            "tip_3": [
                .turkish: "Eşlik eden vücut dilini arayın",
                .english: "Look for accompanying body language",
                .spanish: "Busca el lenguaje corporal que acompaña",
                .chinese: "寻找伴随的身体语言"
            ],
            "tip_4": [
                .turkish: "Her kedinin benzersiz ses kalıpları vardır",
                .english: "Each cat has unique vocal patterns",
                .spanish: "Cada gato tiene patrones vocales únicos",
                .chinese: "每只猫都有独特的声音模式"
            ],
            "language_settings": [
                .turkish: "Dil Ayarları",
                .english: "Language Settings",
                .spanish: "Configuración de Idioma",
                .chinese: "语言设置"
            ],
            "app_language": [
                .turkish: "Uygulama Dili",
                .english: "App Language",
                .spanish: "Idioma de la Aplicación",
                .chinese: "应用语言"
            ],
            "premium_subscription": [
                .turkish: "Premium Abonelik",
                .english: "Premium Subscription",
                .spanish: "Suscripción Premium",
                .chinese: "高级订阅"
            ],
            "upgrade_to_premium": [
                .turkish: "Premium özellikleri açın",
                .english: "Unlock premium features",
                .spanish: "Desbloquea funciones premium",
                .chinese: "解锁高级功能"
            ],
            "my_cats": [
                .turkish: "Kedilerim",
                .english: "My Cats",
                .spanish: "Mis Gatos",
                .chinese: "我的猫"
            ],
            "add_cat": [
                .turkish: "Kedi Ekle",
                .english: "Add Cat",
                .spanish: "Agregar Gato",
                .chinese: "添加猫"
            ],
            "cat_name_required": [
                .turkish: "Kedi adı gereklidir.",
                .english: "Cat name is required.",
                .spanish: "El nombre del gato es requerido.",
                .chinese: "需要猫的名字。"
            ],
            "no_cats_yet": [
                .turkish: "Henüz kedi eklenmedi.",
                .english: "No cats added yet.",
                .spanish: "Aún no se han agregado gatos.",
                .chinese: "还没有添加猫。"
            ],
            "logout": [
                .turkish: "Çıkış Yap",
                .english: "Logout",
                .spanish: "Cerrar Sesión",
                .chinese: "退出登录"
            ],
            "delete_account": [
                .turkish: "Hesabı Sil",
                .english: "Delete Account",
                .spanish: "Eliminar Cuenta",
                .chinese: "删除账户"
            ],
            "premium_active": [
                .turkish: "Premium Aktif",
                .english: "Premium Active",
                .spanish: "Premium Activo",
                .chinese: "高级版激活"
            ],
            "free_plan": [
                .turkish: "Ücretsiz Plan",
                .english: "Free Plan",
                .spanish: "Plan Gratuito",
                .chinese: "免费计划"
            ],
            "current_plan": [
                .turkish: "Mevcut Plan",
                .english: "Current Plan",
                .spanish: "Plan Actual",
                .chinese: "当前计划"
            ],
            "unlock_features": [
                .turkish: "Tüm özellikleri açın",
                .english: "Unlock all features",
                .spanish: "Desbloquea todas las funciones",
                .chinese: "解锁所有功能"
            ],
            "premium_cats": [
                .turkish: "Premium Kediler",
                .english: "Premium Cats",
                .spanish: "Gatos Premium",
                .chinese: "高级猫咪"
            ],
            "features_title": [
                .turkish: "Premium Özellikler",
                .english: "Premium Features",
                .spanish: "Características Premium",
                .chinese: "高级功能"
            ],
            "ai_features": [
                .turkish: "AI Özellikleri",
                .english: "AI Features",
                .spanish: "Características de IA",
                .chinese: "AI功能"
            ],
            "health_tracking": [
                .turkish: "Sağlık Takibi",
                .english: "Health Tracking",
                .spanish: "Seguimiento de Salud",
                .chinese: "健康追踪"
            ],
            "general_features": [
                .turkish: "Genel Özellikler",
                .english: "General Features",
                .spanish: "Características Generales",
                .chinese: "一般功能"
            ],
            "unlimited_cats": [
                .turkish: "Sınırsız Kedi Ekleme",
                .english: "Unlimited Cat Adding",
                .spanish: "Agregar Gatos Ilimitados",
                .chinese: "无限添加猫咪"
            ],
            "advanced_health_tracking": [
                .turkish: "Gelişmiş Sağlık Takibi",
                .english: "Advanced Health Tracking",
                .spanish: "Seguimiento Avanzado de Salud",
                .chinese: "高级健康追踪"
            ],
            "priority_support": [
                .turkish: "Öncelikli Destek",
                .english: "Priority Support",
                .spanish: "Soporte Prioritario",
                .chinese: "优先支持"
            ],
            "no_ads": [
                .turkish: "Reklamsız Deneyim",
                .english: "Ad-Free Experience",
                .spanish: "Experiencia Sin Anuncios",
                .chinese: "无广告体验"
            ],
            "ai_analysis": [
                .turkish: "AI Analizi",
                .english: "AI Analysis",
                .spanish: "Análisis con IA",
                .chinese: "AI分析"
            ],
            "health_ai_analysis": [
                .turkish: "AI Sağlık Analizi",
                .english: "AI Health Analysis",
                .spanish: "Análisis de Salud con IA",
                .chinese: "AI健康分析"
            ],
            "vaccine_reminders": [
                .turkish: "Aşı Hatırlatmaları",
                .english: "Vaccine Reminders",
                .spanish: "Recordatorios de Vacunas",
                .chinese: "疫苗提醒"
            ],
            "detailed_charts": [
                .turkish: "Detaylı Sağlık Grafikleri",
                .english: "Detailed Health Charts",
                .spanish: "Gráficos Detallados de Salud",
                .chinese: "详细健康图表"
            ],
            "subscribe_now": [
                .turkish: "Şimdi Abone Ol",
                .english: "Subscribe Now",
                .spanish: "Suscribirse Ahora",
                .chinese: "立即订阅"
            ],
            "restore_purchases": [
                .turkish: "Satın Alımları Geri Yükle",
                .english: "Restore Purchases",
                .spanish: "Restaurar Compras",
                .chinese: "恢复购买"
            ],
            "manage_subscription": [
                .turkish: "Aboneliği Yönet",
                .english: "Manage Subscription",
                .spanish: "Gestionar Suscripción",
                .chinese: "管理订阅"
            ],
            "continue_without_purchasing": [
                .turkish: "Satın almadan devam et",
                .english: "Continue without purchasing",
                .spanish: "Continuar sin comprar",
                .chinese: "不购买继续"
            ],
            "reload": [
                .turkish: "Yenile",
                .english: "Reload",
                .spanish: "Recargar",
                .chinese: "重新加载"
            ],
            "save_success": [
                .turkish: "Başarıyla kaydedildi!",
                .english: "Saved successfully!",
                .spanish: "¡Guardado exitosamente!",
                .chinese: "保存成功！"
            ],
            "update_success": [
                .turkish: "Güncelleme başarılı!",
                .english: "Update successful!",
                .spanish: "¡Actualización exitosa!",
                .chinese: "更新成功！"
            ],
            "reminder_save_success": [
                .turkish: "Hatırlatma kaydedildi!",
                .english: "Reminder saved!",
                .spanish: "¡Recordatorio guardado!",
                .chinese: "提醒已保存！"
            ],
            "data_refreshed": [
                .turkish: "Veriler yenilendi!",
                .english: "Data refreshed!",
                .spanish: "¡Datos actualizados!",
                .chinese: "数据已刷新！"
            ],
            "no_entries": [
                .turkish: "Henüz kayıt yok",
                .english: "No entries yet",
                .spanish: "Aún no hay entradas",
                .chinese: "暂无记录"
            ],
            "entries": [
                .turkish: "Kayıtlar",
                .english: "Entries",
                .spanish: "Entradas",
                .chinese: "记录"
            ],
            "editable": [
                .turkish: "Düzenlenebilir",
                .english: "Editable",
                .spanish: "Editable",
                .chinese: "可编辑"
            ],
            "chart_title": [
                .turkish: "Kilo Grafiği",
                .english: "Weight Chart",
                .spanish: "Gráfico de Peso",
                .chinese: "体重图表"
            ],
            "average": [
                .turkish: "Ortalama",
                .english: "Average",
                .spanish: "Promedio",
                .chinese: "平均"
            ],
            "values": [
                .turkish: "Değerler",
                .english: "Values",
                .spanish: "Valores",
                .chinese: "数值"
            ],
            "reminders": [
                .turkish: "Hatırlatmalar",
                .english: "Reminders",
                .spanish: "Recordatorios",
                .chinese: "提醒"
            ],
            "last_vaccine": [
                .turkish: "Son Aşı",
                .english: "Last Vaccine",
                .spanish: "Última Vacuna",
                .chinese: "上次疫苗"
            ],
            "next_vaccine": [
                .turkish: "Sonraki Aşı",
                .english: "Next Vaccine",
                .spanish: "Próxima Vacuna",
                .chinese: "下次疫苗"
            ],
            "last_parasite": [
                .turkish: "Son Parazit",
                .english: "Last Parasite",
                .spanish: "Último Parásito",
                .chinese: "上次驱虫"
            ],
            "next_parasite": [
                .turkish: "Sonraki Parazit",
                .english: "Next Parasite",
                .spanish: "Próximo Parásito",
                .chinese: "下次驱虫"
            ],
            "data_entry": [
                .turkish: "Veri Girişi",
                .english: "Data Entry",
                .spanish: "Entrada de Datos",
                .chinese: "数据输入"
            ],
            "sign_in": [
                .turkish: "Giriş Yap",
                .english: "Sign In",
                .spanish: "Iniciar Sesión",
                .chinese: "登录"
            ],
            "sign_up": [
                .turkish: "Kayıt Ol",
                .english: "Sign Up",
                .spanish: "Registrarse",
                .chinese: "注册"
            ],
            "forgot_password": [
                .turkish: "Şifremi Unuttum",
                .english: "Forgot Password",
                .spanish: "Olvidé mi Contraseña",
                .chinese: "忘记密码"
            ],
            "email": [
                .turkish: "E-posta",
                .english: "Email",
                .spanish: "Correo Electrónico",
                .chinese: "邮箱"
            ],
            "email_placeholder": [
                .turkish: "E-posta adresinizi girin",
                .english: "Enter your email",
                .spanish: "Ingresa tu correo electrónico",
                .chinese: "输入您的邮箱"
            ],
            "password": [
                .turkish: "Şifre",
                .english: "Password",
                .spanish: "Contraseña",
                .chinese: "密码"
            ],
            "password_placeholder": [
                .turkish: "Şifrenizi girin",
                .english: "Enter your password",
                .spanish: "Ingresa tu contraseña",
                .chinese: "输入您的密码"
            ],
            "password_requirements": [
                .turkish: "Şifre Gereksinimleri:",
                .english: "Password Requirements:",
                .spanish: "Requisitos de Contraseña:",
                .chinese: "密码要求："
            ],
            "password_length": [
                .turkish: "En az 8 karakter",
                .english: "At least 8 characters",
                .spanish: "Al menos 8 caracteres",
                .chinese: "至少8个字符"
            ],
            "password_letter": [
                .turkish: "En az bir harf",
                .english: "At least one letter",
                .spanish: "Al menos una letra",
                .chinese: "至少一个字母"
            ],
            "password_number": [
                .turkish: "En az bir rakam",
                .english: "At least one number",
                .spanish: "Al menos un número",
                .chinese: "至少一个数字"
            ],
            "password_special": [
                .turkish: "En az bir özel karakter",
                .english: "At least one special character",
                .spanish: "Al menos un carácter especial",
                .chinese: "至少一个特殊字符"
            ],
            "reset_password": [
                .turkish: "Şifre Sıfırla",
                .english: "Reset Password",
                .spanish: "Restablecer Contraseña",
                .chinese: "重置密码"
            ],
            "sign_in_success": [
                .turkish: "Başarıyla giriş yapıldı!",
                .english: "Signed in successfully!",
                .spanish: "¡Sesión iniciada exitosamente!",
                .chinese: "登录成功！"
            ],
            "sign_up_success": [
                .turkish: "Başarıyla kayıt olundu!",
                .english: "Signed up successfully!",
                .spanish: "¡Registro exitoso!",
                .chinese: "注册成功！"
            ],
            "reset_password_sent": [
                .turkish: "Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.",
                .english: "Password reset link sent to your email.",
                .spanish: "Enlace de restablecimiento enviado a tu correo.",
                .chinese: "密码重置链接已发送到您的邮箱。"
            ],
            "fill_all_fields": [
                .turkish: "Lütfen tüm alanları doldurun.",
                .english: "Please fill in all fields.",
                .spanish: "Por favor completa todos los campos.",
                .chinese: "请填写所有字段。"
            ],
            "enter_email": [
                .turkish: "Lütfen e-posta adresinizi girin.",
                .english: "Please enter your email address.",
                .spanish: "Por favor ingresa tu correo electrónico.",
                .chinese: "请输入您的邮箱地址。"
            ],
            "password_requirements_not_met": [
                .turkish: "Şifre gereksinimleri karşılanmıyor.",
                .english: "Password requirements not met.",
                .spanish: "No se cumplen los requisitos de contraseña.",
                .chinese: "密码要求未满足。"
            ],
            "error_loading_cats": [
                .turkish: "Kediler yüklenirken hata oluştu",
                .english: "Error loading cats",
                .spanish: "Error al cargar gatos",
                .chinese: "加载猫时出错"
            ],
            "retry": [
                .turkish: "Tekrar Dene",
                .english: "Retry",
                .spanish: "Reintentar",
                .chinese: "重试"
            ],
            "message": [
                .turkish: "Mesaj",
                .english: "Message",
                .spanish: "Mensaje",
                .chinese: "消息"
            ],
            "ok": [
                .turkish: "Tamam",
                .english: "OK",
                .spanish: "OK",
                .chinese: "确定"
            ],
            "cat_ai": [
                .turkish: "🐱 CatAi",
                .english: "🐱 CatAi",
                .spanish: "🐱 CatAi",
                .chinese: "🐱 CatAi"
            ],
            "date": [
                .turkish: "Tarih",
                .english: "Date",
                .spanish: "Fecha",
                .chinese: "日期"
            ],
            "weight_chart": [
                .turkish: "Kilo",
                .english: "Weight",
                .spanish: "Peso",
                .chinese: "体重"
            ],
            "permanent_limit": [
                .turkish: "Kalıcı Limit",
                .english: "Permanent Limit",
                .spanish: "Límite Permanente",
                .chinese: "永久限制"
            ],
            "premium": [
                .turkish: "👑 Premium",
                .english: "👑 Premium",
                .spanish: "👑 Premium",
                .chinese: "👑 Premium"
            ],
            "free": [
                .turkish: "🆓 Free",
                .english: "🆓 Free",
                .spanish: "🆓 Free",
                .chinese: "🆓 Free"
            ],
            "reset": [
                .turkish: "Reset",
                .english: "Reset",
                .spanish: "Reset",
                .chinese: "重置"
            ],
            "remaining_usage_colon": [
                .turkish: "Kalan Kullanım:",
                .english: "Remaining Usage:",
                .spanish: "Uso Restante:",
                .chinese: "剩余使用次数："
            ],
            "analyzing": [
                .turkish: "Analiz ediliyor...",
                .english: "Analyzing...",
                .spanish: "Analizando...",
                .chinese: "分析中..."
            ],
            "no_photo_taken": [
                .turkish: "Fotoğraf çekilmedi",
                .english: "No photo taken",
                .spanish: "No se tomó foto",
                .chinese: "未拍照"
            ],
            "choose_photo": [
                .turkish: "Fotoğraf Seç",
                .english: "Choose Photo",
                .spanish: "Elegir Foto",
                .chinese: "选择照片"
            ],
            "error": [
                .turkish: "Hata",
                .english: "Error",
                .spanish: "Error",
                .chinese: "错误"
            ],
            "recording_for_10_seconds": [
                .turkish: "10 saniye kayıt yapılıyor...",
                .english: "Recording for 10 seconds...",
                .spanish: "Grabando por 10 segundos...",
                .chinese: "正在录制10秒..."
            ],
            "delete_cat": [
                .turkish: "Kedi Sil",
                .english: "Delete Cat",
                .spanish: "Eliminar Gato",
                .chinese: "删除猫"
            ],
            "are_you_sure_delete_cat": [
                .turkish: "Bu kediyi silmek istediğinizden emin misiniz?",
                .english: "Are you sure you want to delete this cat?",
                .spanish: "¿Estás seguro de que quieres eliminar este gato?",
                .chinese: "您确定要删除这只猫吗？"
            ],
            "are_you_sure_logout": [
                .turkish: "Çıkış yapmak istediğinizden emin misiniz?",
                .english: "Are you sure you want to logout?",
                .spanish: "¿Estás seguro de que quieres cerrar sesión?",
                .chinese: "您确定要退出登录吗？"
            ],
            "usage_summary": [
                .turkish: "📊 Kalan Kullanım Özeti",
                .english: "📊 Remaining Usage Summary",
                .spanish: "📊 Resumen de Uso Restante",
                .chinese: "📊 剩余使用次数摘要"
            ],
            "premium_daily_reset": [
                .turkish: "👑 Premium: Günlük reset",
                .english: "👑 Premium: Daily reset",
                .spanish: "👑 Premium: Reset diario",
                .chinese: "👑 Premium: 每日重置"
            ],
            "free_permanent_limit": [
                .turkish: "🆓 Free: Kalıcı limit",
                .english: "🆓 Free: Permanent limit",
                .spanish: "🆓 Free: Límite permanente",
                .chinese: "🆓 Free: 永久限制"
            ],
            "todays_usage": [
                .turkish: "📊 Bugünkü Kullanım",
                .english: "📊 Today's Usage",
                .spanish: "📊 Uso de Hoy",
                .chinese: "📊 今日使用情况"
            ],
            "all_usage_history": [
                .turkish: "📈 Tüm Kullanım Geçmişi",
                .english: "📈 All Usage History",
                .spanish: "📈 Todo el Historial de Uso",
                .chinese: "📈 所有使用历史"
            ],
            "usage_info": [
                .turkish: "Kullanım Bilgileri",
                .english: "Usage Information",
                .spanish: "Información de Uso",
                .chinese: "使用信息"
            ],
            "tamam": [
                .turkish: "Tamam",
                .english: "OK",
                .spanish: "OK",
                .chinese: "确定"
            ],
            "cat_name": [
                .turkish: "Kedi Adı",
                .english: "Cat Name",
                .spanish: "Nombre del Gato",
                .chinese: "猫的名字"
            ],
            "edit_cat": [
                .turkish: "Kedi Düzenle",
                .english: "Edit Cat",
                .spanish: "Editar Gato",
                .chinese: "编辑猫"
            ],
            "food_amount_gr": [
                .turkish: "Mama Miktarı (gr)",
                .english: "Food Amount (gr)",
                .spanish: "Cantidad de Comida (gr)",
                .chinese: "食物量（克）"
            ],
            "weight_kg": [
                .turkish: "Kilo (kg)",
                .english: "Weight (kg)",
                .spanish: "Peso (kg)",
                .chinese: "体重（公斤）"
            ],
            "edit_entry": [
                .turkish: "Kayıt Düzenle",
                .english: "Edit Entry",
                .spanish: "Editar Entrada",
                .chinese: "编辑记录"
            ],
            "edit_reminders": [
                .turkish: "Hatırlatmaları Düzenle",
                .english: "Edit Reminders",
                .spanish: "Editar Recordatorios",
                .chinese: "编辑提醒"
            ],
            "edit_reminders_for": [
                .turkish: "Hatırlatmaları Düzenle -",
                .english: "Edit Reminders -",
                .spanish: "Editar Recordatorios -",
                .chinese: "编辑提醒 -"
            ],
            "confirm_your_email": [
                .turkish: "E-postanızı Onaylayın",
                .english: "Confirm Your Email",
                .spanish: "Confirma tu Correo",
                .chinese: "确认您的邮箱"
            ],
            "confirmation_email_sent": [
                .turkish: "Onay e-postası gönderildi:",
                .english: "We've sent a confirmation email to:",
                .spanish: "Hemos enviado un correo de confirmación a:",
                .chinese: "我们已向以下地址发送确认邮件："
            ],
            "check_email_instructions": [
                .turkish: "Lütfen e-postanızı kontrol edin ve uygulamaya erişmek için onay bağlantısına tıklayın.",
                .english: "Please check your email and click the confirmation link to access the app.",
                .spanish: "Por favor revisa tu correo y haz clic en el enlace de confirmación para acceder a la app.",
                .chinese: "请检查您的邮箱并点击确认链接以访问应用。"
            ],
            "sign_out": [
                .turkish: "Çıkış Yap",
                .english: "Sign Out",
                .spanish: "Cerrar Sesión",
                .chinese: "退出登录"
            ],
            "resend_email": [
                .turkish: "E-postayı Tekrar Gönder",
                .english: "Resend Email",
                .spanish: "Reenviar Correo",
                .chinese: "重新发送邮件"
            ],
            "app_title": [
                .turkish: "CatAi",
                .english: "CatAi",
                .spanish: "CatAi",
                .chinese: "CatAi"
            ],
            "app_subtitle": [
                .turkish: "AI destekli kedi arkadaşınız",
                .english: "Your AI-powered cat companion",
                .spanish: "Tu compañero felino con IA",
                .chinese: "您的AI猫咪伙伴"
            ],
            "premium_title": [
                .turkish: "👑 Premium",
                .english: "👑 Premium",
                .spanish: "👑 Premium",
                .chinese: "👑 Premium"
            ],
            "done": [
                .turkish: "Tamam",
                .english: "Done",
                .spanish: "Hecho",
                .chinese: "完成"
            ],
            "unlock_premium_features": [
                .turkish: "Premium Özellikleri Açın",
                .english: "Unlock Premium Features",
                .spanish: "Desbloquea Características Premium",
                .chinese: "解锁高级功能"
            ],
            "get_unlimited_access": [
                .turkish: "Tüm AI özelliklerine sınırsız erişim elde edin",
                .english: "Get unlimited access to all AI features",
                .spanish: "Obtén acceso ilimitado a todas las características de IA",
                .chinese: "获得所有AI功能的无限访问权限"
            ],
            "unlimited_access_message": [
                .turkish: "Tüm özelliklere sınırsız erişiminiz var",
                .english: "You have unlimited access to all features",
                .spanish: "Tienes acceso ilimitado a todas las características",
                .chinese: "您拥有所有功能的无限访问权限"
            ],
            "sandbox_mode": [
                .turkish: "🐱 Sandbox Modu",
                .english: "🐱 Sandbox Mode",
                .spanish: "🐱 Modo Sandbox",
                .chinese: "🐱 沙盒模式"
            ],
            "premium_benefits": [
                .turkish: "Premium Faydalar",
                .english: "Premium Benefits",
                .spanish: "Beneficios Premium",
                .chinese: "高级版福利"
            ],
            "choose_your_plan": [
                .turkish: "Planınızı Seçin",
                .english: "Choose Your Plan",
                .spanish: "Elige tu Plan",
                .chinese: "选择您的计划"
            ],
            "no_subscription_plans": [
                .turkish: "Abonelik planı mevcut değil",
                .english: "No subscription plans available",
                .spanish: "No hay planes de suscripción disponibles",
                .chinese: "没有可用的订阅计划"
            ],
            "subscribe": [
                .turkish: "Abone Ol",
                .english: "Subscribe",
                .spanish: "Suscribirse",
                .chinese: "订阅"
            ],
            "previous": [
                .turkish: "Önceki",
                .english: "Previous",
                .spanish: "Anterior",
                .chinese: "上一个"
            ],
            "next": [
                .turkish: "Sonraki",
                .english: "Next",
                .spanish: "Siguiente",
                .chinese: "下一个"
            ],
            "get_started": [
                .turkish: "Başlayın",
                .english: "Get Started",
                .spanish: "Comenzar",
                .chinese: "开始使用"
            ],
            "added_on": [
                .turkish: "Eklenme tarihi",
                .english: "Added",
                .spanish: "Agregado",
                .chinese: "添加于"
            ],
            "urination_frequency": [
                .turkish: "İdrar Sıklığı",
                .english: "Urination Frequency",
                .spanish: "Frecuencia de Micción",
                .chinese: "排尿频率"
            ],
            "urine_volume_color": [
                .turkish: "İdrar Miktarı/Rengi",
                .english: "Urine Volume/Color",
                .spanish: "Volumen/Color de Orina",
                .chinese: "尿量/颜色"
            ],
            "defecation_frequency": [
                .turkish: "Dışkılama Sıklığı",
                .english: "Defecation Frequency",
                .spanish: "Frecuencia de Defecación",
                .chinese: "排便频率"
            ],
            "stool_consistency": [
                .turkish: "Dışkı Kıvamı",
                .english: "Stool Consistency",
                .spanish: "Consistencia de Heces",
                .chinese: "粪便质地"
            ],
            "water_consumption": [
                .turkish: "Su Tüketimi (mL)",
                .english: "Water Consumption (mL)",
                .spanish: "Consumo de Agua (mL)",
                .chinese: "饮水量（毫升）"
            ],
            "appetite_changes": [
                .turkish: "İştah Değişiklikleri",
                .english: "Appetite Changes",
                .spanish: "Cambios de Apetito",
                .chinese: "食欲变化"
            ],
            "mobility_jumping": [
                .turkish: "Hareketlilik/Atlama",
                .english: "Mobility/Jumping",
                .spanish: "Movilidad/Saltos",
                .chinese: "活动能力/跳跃"
            ],
            "coat_quality": [
                .turkish: "Tüy Kalitesi",
                .english: "Coat Quality",
                .spanish: "Calidad del Pelaje",
                .chinese: "毛发质量"
            ],
            "mood_changes": [
                .turkish: "Ruh Hali Değişiklikleri",
                .english: "Mood Changes",
                .spanish: "Cambios de Estado de Ánimo",
                .chinese: "情绪变化"
            ]
        ]
        
        return translations[key]?[currentLanguage] ?? key
    }
}
