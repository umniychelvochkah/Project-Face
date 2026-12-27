class_name FaceDefs
extends RefCounted

# Все параметры лица. min/max/default — рабочие диапазоны,
# weight — вклад в оценку сходства.

const CONTINUOUS := [
	# --- форма головы ---
	{"key": "head_width", "min": 0.80, "max": 1.20, "default": 1.00, "weight": 2.2, "tab": "shape",
		"ru": "Ширина головы", "en": "Head width"},
	{"key": "head_height", "min": 0.85, "max": 1.15, "default": 1.00, "weight": 1.8, "tab": "shape",
		"ru": "Высота головы", "en": "Head height"},
	{"key": "jaw_width", "min": 0.30, "max": 1.00, "default": 0.55, "weight": 1.8, "tab": "shape",
		"ru": "Ширина челюсти", "en": "Jaw width"},
	{"key": "chin_length", "min": 0.30, "max": 1.00, "default": 0.60, "weight": 1.2, "tab": "shape",
		"ru": "Форма подбородка", "en": "Chin shape"},
	{"key": "cheekbones", "min": 0.00, "max": 1.00, "default": 0.50, "weight": 1.4, "tab": "shape",
		"ru": "Скулы", "en": "Cheekbones"},
	{"key": "forehead_height", "min": 0.30, "max": 1.00, "default": 0.60, "weight": 1.0, "tab": "shape",
		"ru": "Высота лба", "en": "Forehead height"},
	{"key": "neck_width", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 0.5, "tab": "shape",
		"ru": "Ширина шеи", "en": "Neck width"},
	{"key": "age", "min": 0.00, "max": 1.00, "default": 0.25, "weight": 0.6, "tab": "shape",
		"ru": "Возраст", "en": "Age"},
	{"key": "ear_size", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 0.5, "tab": "shape",
		"ru": "Размер ушей", "en": "Ear size"},
	{"key": "ear_height", "min": 0.00, "max": 1.00, "default": 0.50, "weight": 0.4, "tab": "shape",
		"ru": "Высота ушей", "en": "Ear height"},

	# --- глаза и брови ---
	{"key": "eye_spacing", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 1.4, "tab": "eyes",
		"ru": "Расстояние между глазами", "en": "Eye spacing"},
	{"key": "eye_size", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 1.5, "tab": "eyes",
		"ru": "Размер глаз", "en": "Eye size"},
	{"key": "eye_height", "min": 0.20, "max": 0.80, "default": 0.50, "weight": 1.0, "tab": "eyes",
		"ru": "Высота глаз", "en": "Eye height"},
	{"key": "eye_tilt", "min": -0.50, "max": 0.50, "default": 0.00, "weight": 0.5, "tab": "eyes",
		"ru": "Наклон глаз", "en": "Eye tilt"},
	{"key": "eyelid", "min": 0.00, "max": 1.00, "default": 0.25, "weight": 0.4, "tab": "eyes",
		"ru": "Прикрытые веки", "en": "Eyelids"},
	{"key": "pupil_size", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 0.5, "tab": "eyes",
		"ru": "Размер зрачков", "en": "Pupil size"},
	{"key": "brow_height", "min": 0.20, "max": 0.80, "default": 0.50, "weight": 1.2, "tab": "eyes",
		"ru": "Высота бровей", "en": "Brow height"},
	{"key": "brow_angle", "min": -0.50, "max": 0.50, "default": 0.00, "weight": 0.8, "tab": "eyes",
		"ru": "Наклон бровей", "en": "Brow angle"},
	{"key": "brow_thickness", "min": 0.50, "max": 1.50, "default": 1.00, "weight": 1.0, "tab": "eyes",
		"ru": "Толщина бровей", "en": "Brow thickness"},
	{"key": "brow_spacing", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 0.8, "tab": "eyes",
		"ru": "Расстояние между бровями", "en": "Brow spacing"},

	# --- нос и рот ---
	{"key": "nose_length", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 1.6, "tab": "nose",
		"ru": "Длина носа", "en": "Nose length"},
	{"key": "nose_width", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 1.6, "tab": "nose",
		"ru": "Ширина носа", "en": "Nose width"},
	{"key": "nose_tip", "min": 0.00, "max": 1.00, "default": 0.50, "weight": 0.8, "tab": "nose",
		"ru": "Кончик носа", "en": "Nose tip"},
	{"key": "mouth_width", "min": 0.60, "max": 1.40, "default": 1.00, "weight": 1.4, "tab": "nose",
		"ru": "Ширина рта", "en": "Mouth width"},
	{"key": "mouth_height", "min": 0.30, "max": 0.70, "default": 0.50, "weight": 0.8, "tab": "nose",
		"ru": "Высота рта", "en": "Mouth height"},
	{"key": "lip_thickness", "min": 0.50, "max": 1.50, "default": 1.00, "weight": 1.1, "tab": "nose",
		"ru": "Толщина губ", "en": "Lip thickness"},
	{"key": "smile", "min": -1.00, "max": 1.00, "default": 0.00, "weight": 0.6, "tab": "nose",
		"ru": "Улыбка", "en": "Smile"},
]

const DISCRETE := [
	{
		"key": "head_shape", "default": 0, "weight": 1.1, "tab": "shape", "ru": "Форма головы", "en": "Head shape",
		"options": [
			{"ru": "Овальная", "en": "Oval", "color": ""},
			{"ru": "Круглая", "en": "Round", "color": ""},
			{"ru": "Вытянутая", "en": "Elongated", "color": ""},
			{"ru": "Широкая", "en": "Wide", "color": ""},
			{"ru": "Узкая", "en": "Narrow", "color": ""},
			{"ru": "Квадратная", "en": "Square", "color": ""},
			{"ru": "Высокая", "en": "Tall", "color": ""},
			{"ru": "Прямоугольная", "en": "Rectangular", "color": ""},
			{"ru": "Куполообразная", "en": "Dome", "color": ""},
			{"ru": "Низкая", "en": "Low", "color": ""},
			{"ru": "Яйцевидная", "en": "Egg-shaped", "color": ""},
			{"ru": "Коническая", "en": "Tapered", "color": ""},
			{"ru": "Массивная", "en": "Broad", "color": ""},
			{"ru": "Компактная", "en": "Compact", "color": ""},
			{"ru": "Широкий лоб", "en": "Wide forehead", "color": ""},
			{"ru": "Узкий лоб", "en": "Narrow forehead", "color": ""},
		],
	},
	{
		"key": "face_shape", "default": 0, "weight": 1.1, "tab": "shape", "ru": "Контур лица", "en": "Face contour",
		"options": [
			{"ru": "Нейтральный", "en": "Neutral", "color": ""},
			{"ru": "Мягкий овал", "en": "Soft oval", "color": ""},
			{"ru": "Круг", "en": "Round", "color": ""},
			{"ru": "Квадрат", "en": "Square", "color": ""},
			{"ru": "Сердце", "en": "Heart", "color": ""},
			{"ru": "Ромб", "en": "Diamond", "color": ""},
			{"ru": "Треугольник", "en": "Triangle", "color": ""},
			{"ru": "Трапеция", "en": "Trapezoid", "color": ""},
			{"ru": "Удлинённый", "en": "Long", "color": ""},
			{"ru": "Грушевидный", "en": "Pear", "color": ""},
			{"ru": "Острый подбородок", "en": "Pointed chin", "color": ""},
			{"ru": "Широкие скулы", "en": "High cheekbones", "color": ""},
			{"ru": "Узкие скулы", "en": "Slim cheeks", "color": ""},
			{"ru": "Тяжёлая челюсть", "en": "Strong jaw", "color": ""},
			{"ru": "Короткий подбородок", "en": "Short chin", "color": ""},
			{"ru": "Угловатый", "en": "Angular", "color": ""},
		],
	},
	{
		"key": "eye_type", "default": 0, "weight": 1.1, "tab": "eyes", "ru": "Форма глаз", "en": "Eye shape",
		"options": [
			{"ru": "Классические", "en": "Classic", "color": ""},
			{"ru": "Миндалевидные", "en": "Almond", "color": ""},
			{"ru": "Узкие", "en": "Narrow", "color": ""},
			{"ru": "Прищуренные", "en": "Squint", "color": ""},
			{"ru": "Овальные", "en": "Oval", "color": ""},
			{"ru": "Глубокие", "en": "Deep-set", "color": ""},
			{"ru": "Округлые", "en": "Rounded", "color": ""},
			{"ru": "Складка века", "en": "Creased", "color": ""},
			{"ru": "Распахнутые", "en": "Wide open", "color": ""},
			{"ru": "Лучистые", "en": "Bright", "color": ""},
			{"ru": "С нависанием", "en": "Hooded", "color": ""},
			{"ru": "Удлинённые", "en": "Elongated", "color": ""},
			{"ru": "Широкие", "en": "Broad", "color": ""},
			{"ru": "Светлые веки", "en": "Light lids", "color": ""},
			{"ru": "Открытые", "en": "Open", "color": ""},
			{"ru": "Мягкий прищур", "en": "Soft squint", "color": ""},
		],
	},
	{
		"key": "brow_type", "default": 0, "weight": 1.1, "tab": "eyes", "ru": "Форма бровей", "en": "Brow shape",
		"options": [
			{"ru": "Прямые", "en": "Straight", "color": ""},
			{"ru": "Дугообразные", "en": "Arched", "color": ""},
			{"ru": "Мягкие", "en": "Soft", "color": ""},
			{"ru": "Пологие", "en": "Shallow", "color": ""},
			{"ru": "Светлые", "en": "Light", "color": ""},
			{"ru": "Низкая дуга", "en": "Low arch", "color": ""},
			{"ru": "Рельефные", "en": "Defined", "color": ""},
			{"ru": "С изломом", "en": "Angled", "color": ""},
			{"ru": "Тёмные", "en": "Dark", "color": ""},
			{"ru": "Тонкая дуга", "en": "Fine arch", "color": ""},
			{"ru": "Густые", "en": "Thick", "color": ""},
			{"ru": "Заострённые", "en": "Pointed", "color": ""},
			{"ru": "Ровные", "en": "Even", "color": ""},
			{"ru": "Изящные", "en": "Fine", "color": ""},
			{"ru": "Высокая дуга", "en": "High arch", "color": ""},
			{"ru": "Короткие", "en": "Short", "color": ""},
		],
	},
	{
		"key": "nose_type", "default": 0, "weight": 1.1, "tab": "nose", "ru": "Форма носа", "en": "Nose shape",
		"options": [
			{"ru": "Широкий", "en": "Broad", "color": ""},
			{"ru": "Прямой", "en": "Straight", "color": ""},
			{"ru": "Узкий", "en": "Slim", "color": ""},
			{"ru": "Скруглённый", "en": "Rounded", "color": ""},
			{"ru": "Длинный", "en": "Long", "color": ""},
			{"ru": "Массивный", "en": "Strong", "color": ""},
			{"ru": "Расширенный", "en": "Flared", "color": ""},
			{"ru": "Короткий", "en": "Short", "color": ""},
			{"ru": "Высокий", "en": "High bridge", "color": ""},
			{"ru": "Миниатюрный", "en": "Petite", "color": ""},
			{"ru": "Рельефный", "en": "Defined", "color": ""},
			{"ru": "Компактный", "en": "Compact", "color": ""},
			{"ru": "Плавный", "en": "Smooth", "color": ""},
			{"ru": "Тонкий", "en": "Fine", "color": ""},
			{"ru": "Мягкий", "en": "Soft", "color": ""},
			{"ru": "Низкий", "en": "Low bridge", "color": ""},
		],
	},
	{
		"key": "mouth_type", "default": 0, "weight": 1.1, "tab": "nose", "ru": "Форма губ", "en": "Lip shape",
		"options": [
			{"ru": "Средние", "en": "Medium", "color": ""},
			{"ru": "Полные", "en": "Full", "color": ""},
			{"ru": "Тонкие", "en": "Thin", "color": ""},
			{"ru": "Сжатые", "en": "Pressed", "color": ""},
			{"ru": "Ровные", "en": "Even", "color": ""},
			{"ru": "С изгибом", "en": "Curved", "color": ""},
			{"ru": "Объёмные", "en": "Plump", "color": ""},
			{"ru": "Бантик", "en": "Cupid’s bow", "color": ""},
			{"ru": "Полуулыбка", "en": "Half smile", "color": ""},
			{"ru": "Улыбка", "en": "Smile", "color": ""},
			{"ru": "Прямые", "en": "Straight", "color": ""},
			{"ru": "Узкая линия", "en": "Fine line", "color": ""},
			{"ru": "Мягкие", "en": "Soft", "color": ""},
			{"ru": "Приоткрытые", "en": "Parted", "color": ""},
			{"ru": "Широкая улыбка", "en": "Wide smile", "color": ""},
			{"ru": "Нейтральные", "en": "Neutral", "color": ""},
		],
	},
	{
		"key": "skin", "default": 2, "weight": 3.5, "tab": "shape", "ru": "Тон кожи", "en": "Skin tone",
		"options": [
			{"ru": "Очень светлый", "en": "Very fair", "color": "#f7ddc9"},
			{"ru": "Светлый", "en": "Fair", "color": "#efc9ae"},
			{"ru": "Бежевый", "en": "Beige", "color": "#dfa987"},
			{"ru": "Тёплый", "en": "Warm tan", "color": "#c78a62"},
			{"ru": "Смуглый", "en": "Tan", "color": "#a96c43"},
			{"ru": "Тёмный", "en": "Brown", "color": "#85502c"},
			{"ru": "Очень тёмный", "en": "Dark brown", "color": "#5f371e"},
			{"ru": "Глубокий", "en": "Deep", "color": "#3f2414"},
			{"ru": "Фарфор", "en": "Porcelain", "color": "#ffe5dc"},
			{"ru": "Персиковый", "en": "Peach", "color": "#f9c9ad"},
			{"ru": "Песочный", "en": "Sand", "color": "#e7b890"},
			{"ru": "Оливковый", "en": "Olive", "color": "#c99c6f"},
			{"ru": "Медовый", "en": "Honey", "color": "#d19157"},
			{"ru": "Бронза", "en": "Bronze", "color": "#a77350"},
			{"ru": "Каштан", "en": "Chestnut", "color": "#80513e"},
			{"ru": "Эспрессо", "en": "Espresso", "color": "#603d32"},
		],
	},
	{
		"key": "hair_style", "default": 2, "weight": 3.2, "tab": "style", "ru": "Причёска", "en": "Hair style",
		"options": [
			{"ru": "Лысина", "en": "Bald", "color": ""},
			{"ru": "Ёжик", "en": "Buzz cut", "color": ""},
			{"ru": "Короткие", "en": "Short", "color": ""},
			{"ru": "Пробор", "en": "Side part", "color": ""},
			{"ru": "Кудри", "en": "Curly", "color": ""},
			{"ru": "Длинные", "en": "Long", "color": ""},
			{"ru": "Каре", "en": "Bob", "color": ""},
			{"ru": "Хвост", "en": "Ponytail", "color": ""},
			{"ru": "Афро", "en": "Afro", "color": ""},
			{"ru": "Пучок", "en": "Bun", "color": ""},
			{"ru": "Зачёс", "en": "Swept", "color": ""},
			{"ru": "Длинные волны", "en": "Long waves", "color": ""},
			{"ru": "Укладка назад", "en": "Brushed back", "color": ""},
			{"ru": "Каскад", "en": "Layers", "color": ""},
			{"ru": "Короткий пробор", "en": "Short part", "color": ""},
			{"ru": "Объёмные волны", "en": "Voluminous waves", "color": ""},
		],
	},
	{
		"key": "hair_color", "default": 2, "weight": 2.2, "tab": "style", "ru": "Цвет волос", "en": "Hair color",
		"options": [
			{"ru": "Чёрный", "en": "Black", "color": "#141414"},
			{"ru": "Тёмно-каштановый", "en": "Dark brown", "color": "#2b211c"},
			{"ru": "Каштановый", "en": "Brown", "color": "#4a3225"},
			{"ru": "Светло-каштановый", "en": "Light brown", "color": "#6b4630"},
			{"ru": "Русый", "en": "Chestnut", "color": "#9a6a3d"},
			{"ru": "Рыжий", "en": "Ginger", "color": "#b97a3f"},
			{"ru": "Блонд", "en": "Blonde", "color": "#d9b06f"},
			{"ru": "Платиновый", "en": "Platinum", "color": "#e8dfc8"},
			{"ru": "Седой", "en": "Grey", "color": "#8c8c8c"},
			{"ru": "Белый", "en": "White", "color": "#e9e7e1"},
			{"ru": "Графит", "en": "Graphite", "color": "#44444b"},
			{"ru": "Медный", "en": "Copper", "color": "#b65027"},
			{"ru": "Махагон", "en": "Mahogany", "color": "#743326"},
			{"ru": "Пепельный", "en": "Ash", "color": "#b2a08e"},
			{"ru": "Пшеничный", "en": "Wheat", "color": "#e9c893"},
			{"ru": "Шоколад", "en": "Chocolate", "color": "#39221b"},
		],
	},
	{
		"key": "eye_color", "default": 0, "weight": 1.0, "tab": "eyes", "ru": "Цвет глаз", "en": "Eye color",
		"options": [
			{"ru": "Тёмно-карие", "en": "Dark brown", "color": "#2e1d12"},
			{"ru": "Карие", "en": "Brown", "color": "#5a3a1e"},
			{"ru": "Ореховые", "en": "Hazel", "color": "#7a6a3a"},
			{"ru": "Зелёные", "en": "Green", "color": "#4f7a52"},
			{"ru": "Голубые", "en": "Blue", "color": "#4f7fa8"},
			{"ru": "Серые", "en": "Grey", "color": "#7f8a96"},
			{"ru": "Янтарные", "en": "Amber", "color": "#a8782f"},
			{"ru": "Чёрные", "en": "Black", "color": "#171717"},
			{"ru": "Синие", "en": "Deep blue", "color": "#244c83"},
			{"ru": "Ледяные", "en": "Ice", "color": "#9abbd0"},
			{"ru": "Серо-зелёные", "en": "Grey-green", "color": "#708578"},
			{"ru": "Изумрудные", "en": "Emerald", "color": "#28664e"},
			{"ru": "Медовые", "en": "Honey", "color": "#976136"},
			{"ru": "Оливковые", "en": "Olive", "color": "#737244"},
			{"ru": "Бирюзовые", "en": "Teal", "color": "#387979"},
			{"ru": "Стальные", "en": "Steel", "color": "#526775"},
		],
	},
	{
		"key": "facial_hair", "default": 0, "weight": 2.4, "tab": "style", "ru": "Борода и усы", "en": "Facial hair",
		"options": [
			{"ru": "Нет", "en": "None", "color": ""},
			{"ru": "Щетина", "en": "Stubble", "color": ""},
			{"ru": "Усы", "en": "Mustache", "color": ""},
			{"ru": "Козлиная бородка", "en": "Goatee", "color": ""},
			{"ru": "Борода", "en": "Full beard", "color": ""},
			{"ru": "Длинная борода", "en": "Long beard", "color": ""},
			{"ru": "Карандаш", "en": "Pencil", "color": ""},
			{"ru": "Шеврон", "en": "Chevron", "color": ""},
			{"ru": "Закрученные усы", "en": "Handlebar", "color": ""},
			{"ru": "Подкова", "en": "Horseshoe", "color": ""},
			{"ru": "Островок", "en": "Soul patch", "color": ""},
			{"ru": "Бакенбарды", "en": "Sideburns", "color": ""},
			{"ru": "Кант", "en": "Chin strap", "color": ""},
			{"ru": "Ван Дейк", "en": "Van Dyke", "color": ""},
			{"ru": "Утиный хвост", "en": "Ducktail", "color": ""},
			{"ru": "Короткая борода", "en": "Short boxed", "color": ""},
		],
	},
	{
		"key": "glasses", "default": 0, "weight": 1.8, "tab": "style", "ru": "Очки", "en": "Glasses",
		"options": [
			{"ru": "Нет", "en": "None", "color": ""},
			{"ru": "Круглые", "en": "Round", "color": ""},
			{"ru": "Квадратные", "en": "Square", "color": ""},
			{"ru": "Солнцезащитные", "en": "Sunglasses", "color": ""},
			{"ru": "Тонкая оправа", "en": "Thin frame", "color": ""},
			{"ru": "Авиаторы", "en": "Aviators", "color": ""},
			{"ru": "Кошачий глаз", "en": "Cat eye", "color": ""},
			{"ru": "Латунь", "en": "Brass", "color": ""},
			{"ru": "Черепаховые", "en": "Tortoiseshell", "color": ""},
			{"ru": "Без ободка", "en": "Rimless", "color": ""},
			{"ru": "Восьмиугольные", "en": "Octagonal", "color": ""},
			{"ru": "Прозрачные", "en": "Crystal", "color": ""},
			{"ru": "Тёмно-синие", "en": "Navy", "color": ""},
			{"ru": "Спортивные", "en": "Sport", "color": ""},
			{"ru": "Узкие овальные", "en": "Slim oval", "color": ""},
			{"ru": "Дымчатые", "en": "Tea tint", "color": ""},
		],
	},
	{
		"key": "outfit", "default": 0, "weight": 0.5, "tab": "style", "ru": "Одежда", "en": "Outfit",
		"options": [
			{"ru": "Футболка", "en": "T-shirt", "color": ""},
			{"ru": "Рубашка", "en": "Shirt", "color": ""},
			{"ru": "Худи", "en": "Hoodie", "color": ""},
			{"ru": "Костюм", "en": "Suit", "color": ""},
			{"ru": "Блуза", "en": "Blouse", "color": ""},
			{"ru": "Водолазка", "en": "Turtleneck", "color": ""},
			{"ru": "Смокинг", "en": "Tuxedo", "color": ""},
			{"ru": "Джинсовка", "en": "Denim jacket", "color": ""},
			{"ru": "Поло", "en": "Polo", "color": ""},
			{"ru": "Кожаная куртка", "en": "Leather jacket", "color": ""},
			{"ru": "Свитер", "en": "Sweater", "color": ""},
			{"ru": "Песочный пиджак", "en": "Tan blazer", "color": ""},
			{"ru": "Клетчатая рубашка", "en": "Plaid shirt", "color": ""},
			{"ru": "Медицинская форма", "en": "Scrubs", "color": ""},
			{"ru": "Шарф", "en": "Scarf", "color": ""},
			{"ru": "Костюм в полоску", "en": "Pinstripe suit", "color": ""},
		],
	},
	{
		"key": "outfit_color", "default": 0, "weight": 0.0, "tab": "style", "ru": "Цвет одежды", "en": "Outfit color",
		"first_number": 0,
		"options": [
			{"ru": "Исходный", "en": "Original", "color": ""},
			{"ru": "Белый", "en": "White", "color": "#f5f5f5"},
			{"ru": "Чёрный", "en": "Black", "color": "#191a1e"},
			{"ru": "Красный", "en": "Red", "color": "#dc3038"},
			{"ru": "Синий", "en": "Blue", "color": "#2956c9"},
			{"ru": "Зелёный", "en": "Green", "color": "#288552"},
			{"ru": "Жёлтый", "en": "Yellow", "color": "#f2cb39"},
			{"ru": "Оранжевый", "en": "Orange", "color": "#ee802b"},
			{"ru": "Фиолетовый", "en": "Purple", "color": "#854bc2"},
			{"ru": "Розовый", "en": "Pink", "color": "#ec82ac"},
			{"ru": "Голубой", "en": "Sky blue", "color": "#78bcec"},
			{"ru": "Бирюзовый", "en": "Turquoise", "color": "#23b8ac"},
			{"ru": "Бордовый", "en": "Burgundy", "color": "#821f3d"},
			{"ru": "Коричневый", "en": "Brown", "color": "#805035"},
			{"ru": "Бежевый", "en": "Beige", "color": "#d9bc93"},
			{"ru": "Серый", "en": "Grey", "color": "#858992"},
		],
	},
]


static func defaults() -> Dictionary:
	var out := {}
	for d in CONTINUOUS:
		out[d["key"]] = d["default"]
	for d in DISCRETE:
		out[d["key"]] = d["default"]
	return out


static func all_defs() -> Array:
	var out: Array = []
	out.append_array(CONTINUOUS)
	out.append_array(DISCRETE)
	return out


static func continuous() -> Array:
	return CONTINUOUS


static func discrete() -> Array:
	return DISCRETE


static func def_of(key: String) -> Dictionary:
	for d in CONTINUOUS:
		if d["key"] == key:
			return d
	for d in DISCRETE:
		if d["key"] == key:
			return d
	return {}


static func option(def: Dictionary, index: int) -> Dictionary:
	var opts: Array = def.get("options", [])
	if opts.is_empty():
		return {}
	return opts[clampi(index, 0, opts.size() - 1)]


static func option_color(key: String, index: int) -> Color:
	var d := def_of(key)
	var o := option(d, index)
	var hex := String(o.get("color", "#ffffff"))
	if hex == "":
		return Color.WHITE
	return Color(hex)


static func label(d: Dictionary) -> String:
	return String(d["ru"]) if _ru() else String(d["en"])


static func option_label(o: Dictionary) -> String:
	return String(o["ru"]) if _ru() else String(o["en"])


static func _ru() -> bool:
	return Loc.lang == "ru"
