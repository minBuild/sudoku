// 도시 랜드마크 목록. 그림은 `assets/world/art/<스프라이트>.png` (map_art.dart 참고).
//
// 순서가 우선순위다: 지도에서 서로 많이 겹치면 앞선 것만 보이고, 확대하면 나머지가 나타난다.
// 넣지 않는 것: 종교 성지·분쟁 지역, 술·도박을 떠올리게 하는 그림(연령 등급), 이미지 사용에
// 허락이 필요한 현대 건축물·조각(시드니 오페라하우스, 리우 예수상, 아토미움 등). 이런 도시는
// 음식·동물·옛 건축물로 대신한다.

/// 도시 ID → 랜드마크 스프라이트.
const kLandmarks = <String, String>{
  // 1차: 대표 랜드마크
  'paris-fr': 'lm_eiffel',
  'new-york-us': 'lm_liberty',
  'london-gb': 'lm_bigben',
  'cairo-eg': 'lm_pyramids',
  'rome-it': 'lm_colosseum',
  'tokyo-jp': 'lm_fuji',
  'agra-in': 'lm_tajmahal',
  'seoul-kr': 'lm_sungnyemun',
  'beijing-cn': 'lm_templeofheaven',
  'moscow-ru': 'lm_stbasil',
  'athens-gr': 'lm_parthenon',
  'istanbul-tr': 'lm_hagiasophia',
  'berlin-de': 'lm_brandenburg',
  'amsterdam-nl': 'lm_windmill',
  'lisbon-pt': 'lm_belem',
  'prague-cz': 'lm_charlesbridge',
  'madrid-es': 'lm_alcala',
  'bangkok-th': 'lm_watarun',
  'osaka-jp': 'lm_osakacastle',
  'kyoto-jp': 'lm_torii',
  'hong-kong-hk': 'lm_junk',
  'shanghai-cn': 'lm_pavilion',
  'mumbai-in': 'lm_gatewayindia',
  'kathmandu-np': 'lm_stupa',
  'sydney-au': 'lm_kangaroo',
  'washington-d-c-us': 'lm_capitol',
  'mexico-city-mx': 'lm_teotihuacan',
  'rio-de-janeiro-br': 'lm_sugarloaf',
  'havana-cu': 'lm_classiccar',
  'san-francisco-us': 'lm_cablecar',
  'los-angeles-us': 'lm_palms',
  'cape-town-za': 'lm_tablemountain',
  'nairobi-ke': 'lm_giraffe',
  // 2차: 도시 중요도 순
  'sao-paulo-br': 'lm_secathedral', // 세 대성당
  'kolkata-in': 'lm_victoriamemorial', // 빅토리아 기념관
  'lagos-ng': 'lm_danfo', // 단포 미니버스
  'jakarta-id': 'lm_monas', // 모나스 독립기념탑
  'bogota-co': 'lm_monserrate', // 몬세라테 언덕
  'santiago-cl': 'lm_condor', // 안데스 콘도르
  'singapore-sg': 'lm_chilicrab', // 칠리 크랩
  'riyadh-sa': 'lm_masmak', // 마스마크 요새
  'buenos-aires-ar': 'lm_tango', // 탱고
  'manila-ph': 'lm_jeepney', // 지프니
  'chicago-us': 'lm_chicagowater', // 시카고 급수탑
  'lima-pe': 'lm_ceviche', // 세비체
  'tehran-ir': 'lm_azadi', // 아자디 타워
  'kinshasa-cd': 'lm_okapi', // 오카피
  'taipei-tw': 'lm_jadecabbage', // 취옥백채
  'bengaluru-in': 'lm_vidhanasoudha', // 비다나 소다
  'miami-us': 'lm_lifeguard', // 사우스비치 구조대 탑
  'toronto-ca': 'lm_raccoon', // 너구리
  'baghdad-iq': 'lm_lamassu', // 라마수 (이라크 박물관)
  'atlanta-us': 'lm_peach', // 복숭아 (피치 스테이트)
  'houston-us': 'lm_rocket', // 우주 센터 로켓
  'melbourne-au': 'lm_flinders', // 플린더스 스트리트 역
  'chengdu-cn': 'lm_panda', // 판다
  'monterrey-mx': 'lm_cerrosilla', // 세로 데 라 시야
  'urumqi-cn': 'lm_tianchi', // 톈산 천지
  'johannesburg-za': 'lm_goldmine', // 금광
  'kabul-af': 'lm_pomegranate', // 석류
  'casablanca-ma': 'lm_tagine', // 타진
  'addis-ababa-et': 'lm_jebena', // 제베나 커피
  'caracas-ve': 'lm_arepa', // 아레파
  'kiev-ua': 'lm_stsophia', // 성 소피아 대성당
  'dakar-sn': 'lm_baobab', // 바오바브 (국가 상징)
  'vienna-at': 'lm_riesenrad', // 프라터 대관람차
  'vancouver-ca': 'lm_lionsgate', // 라이언스 게이트 다리
  'denver-us': 'lm_rockies', // 로키산맥
  'tashkent-uz': 'lm_madrasa', // 마드라사
  'dubai-ae': 'lm_camel', // 사막 낙타
  'auckland-nz': 'lm_kiwi', // 키위 새
  'stockholm-se': 'lm_dalahorse', // 달라 목마
  'geneva-ch': 'lm_jetdeau', // 제트 분수
  'new-delhi-in': 'lm_indiagate', // 인디아 게이트
  'delhi-in': 'lm_qutubminar', // 쿠트브 미나르
  'dhaka-bd': 'lm_rickshaw', // 사이클 릭샤
  'karachi-pk': 'lm_truckart', // 트럭 아트
  'guangzhou-cn': 'lm_dimsum', // 딤섬
  'shenzhen-cn': 'lm_drone', // 드론의 도시
  'wuhan-cn': 'lm_yellowcrane', // 황학루
  'tianjin-cn': 'lm_tianjineye', // 톈진의 눈 대관람차
  'chennai-in': 'lm_autorickshaw', // 오토릭샤
  'lahore-pk': 'lm_badshahi', // 바드샤히 모스크
  'chongqing-cn': 'lm_hotpot', // 훠궈
  'hyderabad-in': 'lm_charminar', // 차르미나르
  'philadelphia-us': 'lm_libertybell', // 자유의 종
  'ahmedabad-in': 'lm_kite', // 연날리기 축제
  'ho-chi-minh-city-vn': 'lm_banhmi', // 반미
  'luanda-ao': 'lm_sable', // 자이언트 세이블 영양
  'barcelona-es': 'lm_gaudilizard', // 구엘 공원 모자이크 도마뱀
  'dallas-us': 'lm_cowboyboots', // 카우보이 부츠
  'shenyeng-cn': 'lm_mukden', // 선양 고궁
  'pune-in': 'lm_shaniwarwada', // 샤니와르 와다
  'st-petersburg-ru': 'lm_winterpalace', // 겨울 궁전
  'boston-us': 'lm_lobster', // 랍스터
  'hanoi-vn': 'lm_onepillar', // 일주사
  'guadalajara-mx': 'lm_mariachi', // 마리아치 (발상지)
  'alexandria-eg': 'lm_pharos', // 알렉산드리아 등대
  'detroit-us': 'lm_motown', // 모타운 음악
  'rangoon-mm': 'lm_shwedagon', // 쉐다곤 파고다
  'xian-cn': 'lm_terracotta', // 병마용
  'porto-alegre-br': 'lm_churrasco', // 슈하스코
  'surat-in': 'lm_diamond', // 다이아몬드 가공
  'abidjan-ci': 'lm_cocoa', // 카카오
  'brasilia-br': 'lm_ipe', // 노란 이페 나무
  'ankara-tr': 'lm_angoracat', // 앙고라 고양이
  'nanjing-cn': 'lm_zhonghua', // 중화문
  'montreal-ca': 'lm_poutine', // 푸틴
  'recife-br': 'lm_frevo', // 프레보 우산
  'harbin-cn': 'lm_icecastle', // 빙설제 얼음성
  'fortaleza-br': 'lm_cashew', // 캐슈 열매
  'phoenix-us': 'lm_saguaro', // 사와로 선인장
  'salvador-br': 'lm_lacerda', // 라세르다 엘리베이터
  'algiers-dz': 'lm_casbah', // 카스바
  'pyongyang-kp': 'lm_naengmyeon', // 평양냉면
  'medellin-co': 'lm_metrocable', // 메트로케이블
  'kano-ng': 'lm_dyepits', // 코파르 마타 염색장
  'tel-aviv-yafo-il': 'lm_jaffaclock', // 야파 시계탑
  'curitiba-br': 'lm_araucaria', // 아라우카리아 소나무
  'seattle-us': 'lm_seattlecoffee', // 커피와 비
  'jeddah-sa': 'lm_albalad', // 알발라드 산호석 집
  'hangzhou-cn': 'lm_leifeng', // 뇌봉탑
  'milan-it': 'lm_duomomilan', // 밀라노 대성당
  'kunming-cn': 'lm_stoneforest', // 석림
  'dar-es-salaam-tz': 'lm_kilimanjaro', // 킬리만자로 (탄자니아 대표)
  'jaipur-in': 'lm_hawamahal', // 하와 마할
  'san-diego-us': 'lm_sealion', // 바다사자
  'frankfurt-de': 'lm_romer', // 뢰머 광장
  'surabaya-id': 'lm_sharkcroc', // 상어와 악어 (도시 이름 유래)
  'aleppo-sy': 'lm_aleppocitadel', // 알레포 성채
  'durban-za': 'lm_surfboard', // 서핑
  'zhengzhou-cn': 'lm_shaolin', // 소림사
  'minneapolis-us': 'lm_loon', // 아비새 (주 새)
  'lanzhou-cn': 'lm_lamian', // 우육면
  'sapporo-jp': 'lm_sapporoclock', // 삿포로 시계탑
  'guayaquil-ec': 'lm_tortoise', // 갈라파고스 땅거북
  'mashhad-ir': 'lm_saffron', // 사프란
  'damascus-sy': 'lm_damaskrose', // 다마스크 장미
  'nagpur-in': 'lm_orange', // 오렌지의 도시
  'bandung-id': 'lm_gedungsate', // 그둥 사테
  'tampa-us': 'lm_manatee', // 매너티
  'cali-co': 'lm_maracas', // 마라카스 (살사의 도시)
  'naples-it': 'lm_pizza', // 나폴리 피자
  'st-louis-us': 'lm_gatewayarch', // 게이트웨이 아치
  'puebla-mx': 'lm_talavera', // 탈라베라 도자기
  'tripoli-ly': 'lm_marcusarch', // 마르쿠스 아우렐리우스 개선문
  'belem-br': 'lm_acai', // 아사이
  'patna-in': 'lm_golghar', // 골가르 곡물 창고
  'santo-domingo-do': 'lm_tambora', // 메렝게 탐보라와 기라
  'accra-gh': 'lm_blackstargate', // 블랙 스타 게이트
  'medan-id': 'lm_batakhouse', // 바탁 전통 가옥
  'maracaibo-ve': 'lm_lightning', // 카타툼보 번개
  'hiroshima-jp': 'lm_itsukushima', // 이쓰쿠시마 신사 도리이
  'sanaa-ye': 'lm_sanaa', // 옛 시가지 탑 가옥
  'bucharest-ro': 'lm_athenaeum', // 루마니아 아테네 음악당
  'hamburg-de': 'lm_speicherstadt', // 슈파이허슈타트 창고 거리
  'brussels-be': 'lm_waffle', // 와플
  'warsaw-pl': 'lm_syrenka', // 인어상 (도시 문장)
  'budapest-hu': 'lm_hungarianparliament', // 국회의사당
  'perth-au': 'lm_quokka', // 쿼카 (로트네스트 섬)
  'kuala-lumpur-my': 'lm_sultanabdulsamad', // 술탄 압둘 사마드 빌딩
  'munich-de': 'lm_pretzel', // 프레첼
  'helsinki-fi': 'lm_sauna', // 사우나
  'zurich-ch': 'lm_grossmunster', // 그로스뮌스터
  'kobenhavn-dk': 'lm_nyhavn', // 뉘하운
  'dublin-ie': 'lm_shamrock', // 샴록
  'edmonton-ca': 'lm_aurora', // 오로라
  'monrovia-lr': 'lm_pygmyhippo', // 피그미하마
  'oslo-no': 'lm_stavechurch', // 스타브 교회
  'kaohsiung-tw': 'lm_dragontiger', // 용호탑
  'san-juan-pr': 'lm_garita', // 엘 모로 요새 초소
  'tunis-tn': 'lm_sidibousaid', // 시디 부 사이드 파란 문
  'baku-az': 'lm_maidentower', // 처녀의 탑
  'asuncion-py': 'lm_chipa', // 치파 빵
  'brisbane-au': 'lm_koala', // 코알라
  'beirut-lb': 'lm_cedar', // 레바논 삼나무
  'pittsburgh-us': 'lm_yellowbridge', // 노란 다리 (다리의 도시)
  'minsk-by': 'lm_wisent', // 유럽들소
  'manaus-br': 'lm_teatroamazonas', // 아마존 극장
  'rabat-ma': 'lm_hassantower', // 하산 탑
  'quito-ec': 'lm_mitaddelmundo', // 적도 기념비
  'antananarivo-mg': 'lm_lemur', // 여우원숭이 (마다가스카르 대표)
  'san-jose-us': 'lm_microchip', // 실리콘밸리
  'qiqihar-cn': 'lm_redcrane', // 두루미
  'isfahan-ir': 'lm_siosepol', // 시오세 다리
  'sacramento-us': 'lm_goldpan', // 골드러시
  'la-paz-bo': 'lm_llama', // 라마
  'abuja-ng': 'lm_zumarock', // 주마 바위
  'harare-zw': 'lm_greatzimbabwe', // 그레이트 짐바브웨
  'tijuana-mx': 'lm_zonkey', // 얼룩말 당나귀
  'montevideo-uy': 'lm_mate', // 마테차
  'bamako-ml': 'lm_djenne', // 젠네 대모스크 (말리 대표)
  'san-antonio-us': 'lm_alamo', // 알라모
  'phnom-penh-kh': 'lm_angkorwat', // 앙코르와트 (캄보디아 대표)
  'cordoba-ar': 'lm_alfajor', // 알파호르
  'maputo-mz': 'lm_periperi', // 페리페리 새우
  'san-salvador-sv': 'lm_pupusa', // 푸푸사
  'lyon-fr': 'lm_fourviere', // 푸르비에르 대성당
  'kampala-ug': 'lm_crestedcrane', // 회색관두루미 (국조)
  'davao-ph': 'lm_philippineeagle', // 필리핀 독수리
  'semarang-id': 'lm_lawangsewu', // 라왕 스우
  'novosibirsk-ru': 'lm_steamtrain', // 시베리아 횡단 열차
  'milwaukee-us': 'lm_cheese', // 치즈 (위스콘신)
  'varanasi-in': 'lm_ghat', // 갠지스 가트
  'pretoria-za': 'lm_jacaranda', // 자카란다 (자카란다 시티)
  'lusaka-zm': 'lm_victoriafalls', // 빅토리아 폭포 (잠비아 대표)
  'yekaterinburg-ru': 'lm_malachite', // 공작석 상자
  'peshawar-pk': 'lm_chappal', // 페샤와리 샌들
  'madurai-in': 'lm_gopuram', // 미낙시 사원 고푸람
  'san-jose-cr': 'lm_treefrog', // 빨간눈청개구리
  'panama-city-pa': 'lm_panamacanal', // 파나마 운하 갑문
  'shiraz-ir': 'lm_persepolis', // 페르세폴리스
  'seville-es': 'lm_giralda', // 히랄다 탑
  'amritsar-in': 'lm_goldentemple', // 황금 사원
  'almaty-kz': 'lm_apple', // 사과의 고향
  'sofia-bg': 'lm_alexandernevsky', // 알렉산드르 넵스키 대성당
  'glasgow-gb': 'lm_highlandcow', // 하일랜드 소
  'ouagadougou-bf': 'lm_djembe', // 젬베
  'ottawa-ca': 'lm_maplesyrup', // 메이플 시럽
  'kazan-ru': 'lm_kazankremlin', // 카잔 크렘린
  'calgary-ca': 'lm_whitehat', // 흰 카우보이 모자 (스탬피드)
  'yerevan-am': 'lm_apricot', // 살구
  'tbilisi-ge': 'lm_khachapuri', // 하차푸리
  'belgrade-rs': 'lm_kalemegdan', // 칼레메그단 요새
  'memphis-us': 'lm_bbqribs', // 바비큐 립
  'amman-jo': 'lm_petra', // 페트라 (요르단 대표)
  'guatemala-gt': 'lm_quetzal', // 케찰 (국조)
  'buffalo-us': 'lm_niagara', // 나이아가라 폭포
  'fez-ma': 'lm_fezhat', // 페즈 모자 (도시 이름 유래)
  'tegucigalpa-hn': 'lm_stela', // 마야 석비 (코판)
  'kingston-jm': 'lm_doctorbird', // 닥터버드 벌새 (국조)
  'managua-ni': 'lm_volcano', // 화산
  'tirana-al': 'lm_bunker', // 알록달록 벙커
  'ulaanbaatar-mn': 'lm_ger', // 게르
  'valparaiso-cl': 'lm_ascensor', // 아센소르와 언덕 집들
  'bishkek-kg': 'lm_kalpak', // 칼팍 모자
  'vientiane-la': 'lm_patuxai', // 빠뚜싸이
  'riga-lv': 'lm_blackheads', // 검은머리 전당
  'muscat-om': 'lm_frankincense', // 유향
  'ashgabat-tm': 'lm_akhalteke', // 아할테케 말
  'zagreb-hr': 'lm_stmarks', // 성 마르코 성당
  'sarajevo-ba': 'lm_sebilj', // 세빌리 분수
  'chisinau-md': 'lm_grapes', // 포도
  'lilongwe-mw': 'lm_cichlid', // 시클리드 (말라위 호수)
  'asmara-er': 'lm_fiattagliero', // 피아트 탈리에로 (비행기 모양 주유소)
  'abu-dhabi-ae': 'lm_falcon', // 매사냥
  'vilnius-lt': 'lm_gediminas', // 게디미나스 탑
  'tallinn-ee': 'lm_tallinntowers', // 구시가지 성벽 탑
  'wellington-nz': 'lm_silverfern', // 은고사리
  'valletta-mt': 'lm_maltesebalcony', // 몰타 발코니
  'maseru-ls': 'lm_basothohat', // 바소토 모자
  'astana-kz': 'lm_dombra', // 돔브라
  'canberra-au': 'lm_wombat', // 웜뱃
  'bandar-seri-begawan-bn': 'lm_kampongayer', // 캄퐁 아예르 수상 마을
  'port-moresby-pg': 'lm_birdofparadise', // 극락조
  'windhoek-na': 'lm_deadvlei', // 데드블레이 사막 (나미비아 대표)
  'georgetown-gy': 'lm_waterlily', // 큰가시연꽃 (국화)
  'nassau-bs': 'lm_flamingo', // 플라밍고 (국조)
  'colombo-lk': 'lm_perahera', // 페라헤라 축제 코끼리
  'gaborone-bw': 'lm_elephant', // 아프리카코끼리
  'suva-fj': 'lm_bure', // 부레 오두막
  'reykjavik-is': 'lm_puffin', // 퍼핀
  'male-mv': 'lm_overwater', // 수상 방갈로
  'thimphu-bt': 'lm_tigersnest', // 탁상 사원 (부탄 대표)
  'hamilton-bm': 'lm_bermudacottage', // 버뮤다 하얀 지붕 집
  'belmopan-bz': 'lm_toucan', // 큰부리새 (국조)
  'nuuk-gl': 'lm_iceberg', // 빙산
  'stanley-fk': 'lm_penguin', // 바위뛰기펭귄
  'belo-horizonte-br': 'lm_paodequeijo', // 팡지케이주
  'busan-kr': 'lm_gamcheon', // 감천문화마을
  'nagoya-jp': 'lm_shachihoko', // 나고야성 금 샤치호코
  'fukuoka-jp': 'lm_yatai', // 야타이 포장마차
  'lucknow-in': 'lm_rumidarwaza', // 루미 다르와자
  'taichung-tw': 'lm_bubbletea', // 버블티 발상지
  'izmir-tr': 'lm_celsus', // 에페소스 셀수스 도서관
  'incheon-kr': 'lm_jjajangmyeon', // 짜장면 (차이나타운)
  'george-town-my': 'lm_durian', // 두리안
  'sendai-jp': 'lm_samuraihelmet', // 다테 마사무네 투구
  'suzhou-cn-2': 'lm_moongate', // 정원 월동문 (苏州; suzhou-cn 은 宿州)
  'khulna-bd': 'lm_bengaltiger', // 순다르반스 벵골호랑이
  'kochi-in': 'lm_chinesenets', // 중국식 어망
  'florence-it': 'lm_duomofirenze', // 피렌체 대성당
  'doha-qa': 'lm_oryx', // 아라비아 오릭스
  'ft-worth-us': 'lm_longhorn', // 텍사스 롱혼
  'indianapolis-us': 'lm_racecar', // 인디 500
  'tabriz-ir': 'lm_persianrug', // 타브리즈 카펫
  'the-hague-nl': 'lm_tulips', // 튤립
  'marseille-fr': 'lm_chateaudif', // 이프성
  'orlando-us': 'lm_alligator', // 앨리게이터
  'mandalay-mm': 'lm_ubein', // 우베인 다리
  'austin-us': 'lm_guitar', // 라이브 음악의 수도
  'kigali-rw': 'lm_gorilla', // 마운틴고릴라
  'port-louis-mu': 'lm_dodo', // 도도새
  'manama-bh': 'lm_pearl', // 진주 채취
  'skopje-mk': 'lm_stonebridge', // 돌다리
  'belfast-gb': 'lm_giantscauseway', // 자이언츠 코즈웨이
  'bratislava-sk': 'lm_bratislavacastle', // 브라티슬라바성
  'ljubljana-si': 'lm_ljubljanadragon', // 용의 다리
  'port-of-spain-tt': 'lm_steelpan', // 스틸팬 (발상지)
  'bern-ch': 'lm_bernbear', // 곰 (도시 이름 유래)
  'bridgetown-bb': 'lm_flyingfish', // 날치
  'papeete-pf': 'lm_tiare', // 티아레 꽃과 우쿨렐레
  'ponta-delgada-pt': 'lm_hydrangea', // 수국 (아소르스)
  'castries-lc': 'lm_pitons', // 피통스 쌍둥이 봉우리
  'saint-george-s-gd': 'lm_nutmeg', // 육두구 (향신료 섬)
  'roseau-dm': 'lm_sisserou', // 시세루앵무 (국조)
  'turin-it': 'lm_mole', // 몰레 안토넬리아나
  'cardiff-gb': 'lm_welshdragon', // 웨일스 붉은 용
  'macau-mo': 'lm_stpauls', // 성 바울 성당 유적
  'edinburgh-gb': 'lm_edinburghcastle', // 에든버러성
  'gibraltar-gi': 'lm_macaque', // 바바리원숭이
  'moroni-km': 'lm_ylangylang', // 일랑일랑 꽃
  'agana-gu': 'lm_lattestone', // 라테 스톤
  'luxembourg-lu': 'lm_adolphe', // 아돌프 다리
  'noumea-nc': 'lm_kagu', // 카구
  'andorra-ad': 'lm_romanesque', // 로마네스크 종탑
  'monaco-mc': 'lm_princespalace', // 대공궁
  'melekeok-pw': 'lm_jellyfish', // 해파리 호수
  'palikir-fm': 'lm_raistone', // 라이 돌돈 (야프)
  'longyearbyen-sj': 'lm_polarbear', // 북극곰
  'willemstad-cw': 'lm_handelskade', // 한델스카더 파스텔 집들
  'oranjestad-aw': 'lm_dividivi', // 디비디비 나무
  'vaduz-li': 'lm_vaduzcastle', // 파두츠성
  'douglas-im': 'lm_manxcat', // 꼬리 없는 맨섬 고양이
  'san-marino-sm': 'lm_guaita', // 과이타 탑
  'grand-turk-tc': 'lm_conch', // 여왕 소라
  'george-town-ky': 'lm_stingray', // 스팅레이 시티
  'vatican-city-va': 'lm_stpeters', // 성 베드로 대성당
};
