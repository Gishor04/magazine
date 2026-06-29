import '../models/article_model.dart';
import '../models/category_model.dart';

class SampleData {
  static final List<ArticleModel> articles = [
    // ── TECHNOLOGY ─────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_tech1',
      title: 'GPT-6 Launched: The Most Advanced AI System Ever Built',
      slug: 'gpt-6-launched',
      description:
          'OpenAI unveils its landmark language model with unprecedented reasoning, multimodal understanding, and creative capabilities that redefine what AI can do.',
      content:
          'The artificial intelligence landscape shifted dramatically today as OpenAI announced GPT-6, a model that outperforms every previous benchmark by a significant margin. Researchers who tested early versions describe experiencing "genuine surprise" at its reasoning depth.\n\nGPT-6 can write software, draft legal documents, compose music, and hold nuanced philosophical debates — all with a coherence that prior generations only hinted at. The model\'s training incorporated 50 trillion tokens and a novel reinforcement-from-human-feedback pipeline.\n\n"This represents a pivotal moment that we have been anticipating for years," said Dr. Lena Park, AI researcher at MIT. "The implications extend well beyond productivity tools."\n\nSafety guardrails have been substantially redesigned. OpenAI partnered with 14 independent safety organizations before the public release, an unprecedented level of pre-launch scrutiny. Enterprise pricing starts at \$0.04 per 1K tokens, with consumer tiers arriving later this quarter.\n\nThe model supports 200,000-token context windows, enabling it to read and reason over entire codebases or books in a single pass. Early developer previews showed it passing bar exams, medical licensing tests, and coding challenges at the 99th-percentile human level.',
      featuredImage:
          'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=800&q=80',
      authorName: 'Sarah Chen',
      categoryName: 'Technology',
      categorySlug: 'technology',
      tags: ['AI', 'OpenAI', 'GPT', 'Machine Learning'],
      isFeatured: true,
      isTrending: true,
      isBreaking: true,
      views: 45200,
      readTime: 8,
      likesCount: 1240,
      commentsCount: 89,
      publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ArticleModel(
      id: 's_tech2',
      title: 'Apple Vision Pro 2: Augmented Reality Finally Goes Mainstream',
      slug: 'apple-vision-pro-2',
      description:
          'Apple\'s second-generation mixed reality headset arrives at half the original price with a lighter form factor and all-day battery that changes everything.',
      content:
          'Apple\'s much-anticipated Vision Pro 2 landed in stores today, and early reviews confirm what analysts had predicted: this is the device that makes spatial computing a daily habit rather than a novelty.\n\nThe new headset weighs 280 grams — 40% lighter than its predecessor — and achieves eight hours of active use on a single charge. The display resolution has jumped to 8K per eye, rendering text so sharply that many users report preferring it to physical screens for reading.\n\nMost significantly, the price drops to \$1,999 — still premium, but within reach of prosumer budgets. A companion app store now lists over 4,000 spatial apps, including office suites, creative tools, and immersive entertainment experiences.\n\n"We\'re at the iPhone 3G moment for spatial computing," said Tim Cook. "The ecosystem is ready, the hardware is ready, and people are ready."\n\nDevelopers report that the new EyeSight feature — which projects a realistic rendering of the wearer\'s eyes outward — dramatically reduces the social barrier of wearing the headset in public spaces.',
      featuredImage:
          'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?w=800&q=80',
      authorName: 'Marcus Webb',
      categoryName: 'Technology',
      categorySlug: 'technology',
      tags: ['Apple', 'AR', 'VR', 'Vision Pro'],
      isFeatured: true,
      isTrending: true,
      views: 32100,
      readTime: 6,
      likesCount: 890,
      commentsCount: 54,
      publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
    ),
    ArticleModel(
      id: 's_tech3',
      title: 'Quantum Computing Breakthrough: 1,000-Qubit Processor Achieved',
      slug: 'quantum-computing-1000-qubit',
      description:
          'IBM and Google jointly announce a stable 1,000-qubit quantum processor, a milestone that unlocks commercial viability for quantum algorithms.',
      content:
          'A joint research team from IBM and Google has demonstrated a 1,000-qubit quantum processor with error rates low enough for commercially relevant computation. This milestone, long considered years away, was achieved through a novel error-correction architecture called "surface lattice encoding."\n\nThe processor successfully factored a 2,048-bit RSA key in under 20 minutes — a computation that would take classical supercomputers millions of years. Cryptographers are already calling for an urgent transition to post-quantum encryption standards.\n\nFor pharmaceutical companies, the immediate application is molecular simulation: the new processor can model protein folding at resolutions impossible for classical hardware, potentially compressing drug discovery timelines from a decade to two years.\n\nThe chips will be available via cloud API to enterprise partners beginning next quarter, with a broader research access program launching six months later.',
      featuredImage:
          'https://images.unsplash.com/photo-1518770660439-4636190af475?w=800&q=80',
      authorName: 'Dr. Priya Nair',
      categoryName: 'Technology',
      categorySlug: 'technology',
      tags: ['Quantum', 'IBM', 'Google', 'Computing'],
      isTrending: true,
      views: 18700,
      readTime: 7,
      likesCount: 634,
      commentsCount: 41,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),

    // ── BUSINESS ───────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_biz1',
      title: 'Stock Market Hits All-Time High as Tech Giants Post Record Earnings',
      slug: 'stock-market-all-time-high',
      description:
          'The S&P 500 surged past 6,800 for the first time in history, driven by blowout quarterly results from Apple, Microsoft, and Nvidia.',
      content:
          'Wall Street celebrated a historic session as the S&P 500 closed above 6,800 for the first time, capping a rally fueled by earnings reports that exceeded even the most optimistic analyst forecasts.\n\nNvidia led gains with a 9% single-day surge after reporting quarterly revenue of \$48 billion, more than double the same period last year. CEO Jensen Huang credited explosive demand for AI training infrastructure.\n\nMicrosoft reported Azure cloud revenue growth of 42% year-over-year, while Apple\'s services segment — now generating \$28 billion per quarter — continues to redefine the company\'s business model.\n\n"We are witnessing the largest value creation in corporate history," said Helena Cross, chief market strategist at Goldman Sachs. "The AI investment cycle has years to run."\n\nThe 10-year Treasury yield remained stable at 4.2%, suggesting bond markets see the rally as fundamentals-driven rather than speculative. Options markets are pricing a 68% chance of further highs before year end.',
      featuredImage:
          'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800&q=80',
      authorName: 'James O\'Brien',
      categoryName: 'Business',
      categorySlug: 'business',
      tags: ['Stocks', 'Wall Street', 'Earnings', 'Economy'],
      isFeatured: true,
      isBreaking: true,
      views: 22400,
      readTime: 5,
      likesCount: 567,
      commentsCount: 73,
      publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ArticleModel(
      id: 's_biz2',
      title: 'Electric Vehicle Sales Surpass Combustion Cars for the First Time',
      slug: 'ev-sales-surpass-gas-cars',
      description:
          'A historic tipping point: globally, more EVs were sold in Q1 2026 than traditional internal combustion vehicles combined.',
      content:
          'The automotive industry crossed a watershed moment in Q1 2026 as electric vehicle sales globally exceeded those of petrol and diesel cars for the first time in history, according to data from the International Energy Agency.\n\nChina accounted for 56% of all EV sales, with BYD overtaking Tesla as the world\'s largest EV maker by volume. In Europe, aggressive subsidy programs and impending combustion engine bans pushed adoption to 68% of new car sales.\n\nTesla retained its lead in North America but faces intensifying competition from Ford\'s F-150 Lightning and the Rivian R2, which both hit record delivery numbers.\n\nChevrolet, Honda, and Hyundai each announced accelerated timelines to phase out combustion engine production lines entirely by 2030, two years ahead of previous commitments.\n\nEnergy analysts note that grid demand from EVs is now a meaningful variable in daily power markets, reshaping electricity pricing patterns across major metro areas and creating new opportunities for smart-charging infrastructure companies.',
      featuredImage:
          'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?w=800&q=80',
      authorName: 'Amara Osei',
      categoryName: 'Business',
      categorySlug: 'business',
      tags: ['EV', 'Tesla', 'Automotive', 'Economy'],
      isTrending: true,
      views: 19300,
      readTime: 5,
      likesCount: 721,
      commentsCount: 66,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ArticleModel(
      id: 's_biz3',
      title: 'Four-Day Work Week Study: Companies Report 22% Productivity Gain',
      slug: 'four-day-week-productivity-study',
      description:
          'A two-year study of 500 companies reveals that a four-day workweek increases output, slashes turnover, and dramatically improves mental health scores.',
      content:
          'The largest longitudinal study of the four-day workweek to date has concluded with results that challenge decades of assumptions about productivity and working hours. Across 500 companies and 60,000 employees in 18 countries, a four-day, 32-hour week delivered a 22% average gain in measurable output.\n\nEmployee turnover fell by 35%, recruitment costs dropped, and sick day usage declined by 18%. Mental health survey scores improved across every demographic group studied.\n\n"This data should end the debate," said Dr. Juliet Schor, lead researcher and Boston College economist. "Longer hours do not produce better outcomes. Rest produces better outcomes."\n\nOf the 500 companies that participated, 481 have chosen to make the four-day week permanent. Several national governments, including Portugal, Japan, and Canada, are now exploring legislation that would make the four-day week a default standard rather than an opt-in experiment.',
      featuredImage:
          'https://images.unsplash.com/photo-1497366216548-37526070297c?w=800&q=80',
      authorName: 'Claire Beaumont',
      categoryName: 'Business',
      categorySlug: 'business',
      tags: ['Work', 'Productivity', 'Workforce', 'Trends'],
      views: 14600,
      readTime: 6,
      likesCount: 1102,
      commentsCount: 148,
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),

    // ── HEALTH & FITNESS ───────────────────────────────────────────────────
    ArticleModel(
      id: 's_health1',
      title: 'Breakthrough Cancer Treatment Shows 94% Remission Rate in Trials',
      slug: 'cancer-treatment-94-percent-remission',
      description:
          'A new CAR-T cell therapy from Stanford Medicine has achieved a 94% remission rate in late-stage pancreatic cancer — one of the deadliest malignancies worldwide.',
      content:
          'Stanford Medicine researchers have published results from a Phase III clinical trial showing a 94% complete remission rate in patients with late-stage pancreatic cancer using a novel CAR-T cell therapy.\n\nPancreatic cancer has historically carried a five-year survival rate below 12%, making it one of the most difficult malignancies to treat. The new therapy — designated STF-204 — engineers a patient\'s own immune cells to recognize and destroy a protein marker highly specific to pancreatic tumor cells.\n\n"We have never seen these numbers in pancreatic cancer," said lead researcher Dr. Michelle Huang. "Some patients who were given weeks to live are now three years cancer-free."\n\nThe FDA has granted Breakthrough Therapy designation, significantly accelerating the approval process. Analysts expect emergency authorization within 18 months. The treatment involves a one-time infusion following a two-week cell preparation period, with side effects notably milder than conventional chemotherapy.',
      featuredImage:
          'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800&q=80',
      authorName: 'Dr. Emily Torres',
      categoryName: 'Health',
      categorySlug: 'health',
      tags: ['Cancer', 'Medicine', 'Research', 'Health'],
      isFeatured: true,
      isBreaking: true,
      views: 28900,
      readTime: 7,
      likesCount: 2341,
      commentsCount: 112,
      publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    ArticleModel(
      id: 's_health2',
      title: '10-Minute Morning Habits That Scientifically Extend Your Lifespan',
      slug: 'morning-habits-lifespan-science',
      description:
          'New research from Harvard identifies five short morning habits with measurable impact on longevity — and none of them require a gym membership.',
      content:
          'A 12-year Harvard cohort study tracking 85,000 adults has pinpointed five morning habits that correlate with significantly lower all-cause mortality. The good news: the most effective habits take under 10 minutes combined.\n\nTop findings: 5 minutes of morning light exposure within 30 minutes of waking regulates cortisol and sleep architecture. A brief cold-water face splash activates the dive reflex, reducing resting heart rate over time. Two minutes of intentional breathing (specifically, the 4-7-8 pattern) lowered inflammatory markers in study participants.\n\nThe researchers found that a simple social connection at morning — even a brief text to a friend — correlated with a 26% lower rate of cardiovascular events over 12 years.\n\nFinally, a protein-forward breakfast (at least 20g) within 90 minutes of waking correlated with the best metabolic outcomes across all age groups studied.\n\n"The compounding effect of these habits over decades is substantial," said Dr. Frank Hu, the study\'s senior author. "Simple consistency beats occasional intensity every time."',
      featuredImage:
          'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&q=80',
      authorName: 'Dr. Rachel Kim',
      categoryName: 'Health',
      categorySlug: 'health',
      tags: ['Fitness', 'Wellness', 'Longevity', 'Habits'],
      isTrending: true,
      views: 16800,
      readTime: 6,
      likesCount: 943,
      commentsCount: 77,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ArticleModel(
      id: 's_health3',
      title: 'The Science of Sleep: Why 7 Hours Is Not Enough for Most Adults',
      slug: 'sleep-science-adults-7-hours',
      description:
          'New sleep research challenges the "7-8 hours" consensus and reveals why individual sleep needs vary far more than guidelines suggest.',
      content:
          'A comprehensive meta-analysis of 47 sleep studies involving over 2 million participants has challenged the widespread belief that 7-8 hours of sleep is universally optimal for adult health.\n\nThe research, published in Nature Medicine, found that optimal sleep duration varies significantly by genetics — specifically, variants in the ADRB1 gene. Roughly 3% of the population genuinely thrives on 6 hours or fewer. A separate 8% performs best with 9-10 hours. For the majority, the sweet spot falls closer to 7.5-8.5 hours.\n\nMore importantly, sleep quality metrics — specifically the ratio of deep NREM sleep to total sleep time — predicted health outcomes more accurately than total duration. Individuals scoring high on sleep quality but low on total hours outperformed those sleeping long but shallowly.\n\nPractical recommendations: consistent wake times (more important than bedtimes), darkness during sleep hours, and avoiding screens 90 minutes before bed all emerged as the highest-leverage interventions.',
      featuredImage:
          'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?w=800&q=80',
      authorName: 'Dr. Matthew Hale',
      categoryName: 'Health',
      categorySlug: 'health',
      tags: ['Sleep', 'Wellness', 'Science', 'Research'],
      views: 11400,
      readTime: 7,
      likesCount: 678,
      commentsCount: 53,
      publishedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),

    // ── TRAVEL ─────────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_travel1',
      title: 'The 15 Most Breathtaking Hidden Destinations of 2026',
      slug: 'hidden-destinations-2026',
      description:
          'Our travel editors spent six months uncovering places the tourist crowds haven\'t found yet — from volcanic lakes in Ethiopia to secret fjords in Greenland.',
      content:
          'The tourism industry\'s relentless march has made true "undiscovered" destinations increasingly rare — but they still exist, and our editors found 15 of them.\n\nAt the top of the list is the Danakil Depression in Ethiopia, a geological spectacle of multicolored hydrothermal pools, active volcanoes, and salt flats that feels more like another planet than Earth. Access requires a local guide, a four-wheel-drive, and a willingness to tolerate 50°C heat — which is exactly why it remains unspoiled.\n\nIn Greenland\'s rarely visited eastern coast, the Scoresby Sound offers 70km-wide fjord landscapes studded with ancient icebergs that dwarf ocean liners. Visitor numbers are capped at 300 per season.\n\nAlso featured: Albania\'s Riviera (Mediterranean beauty at a fraction of Greek prices), the tea plantations of Munnar in India\'s Western Ghats, and Palawan\'s barely-touched northern islands, where private lagoons can be reached only by kayak.\n\n"The common thread," said our travel director, "is effort. The places that require effort to reach still reward you with authenticity."',
      featuredImage:
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=80',
      authorName: 'Nina Santos',
      categoryName: 'Travel',
      categorySlug: 'travel',
      tags: ['Travel', 'Adventure', 'Destinations', 'Explore'],
      isFeatured: true,
      isTrending: true,
      views: 24500,
      readTime: 9,
      likesCount: 1567,
      commentsCount: 203,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ArticleModel(
      id: 's_travel2',
      title: 'Japan\'s New Slow Travel Visa Lets You Stay 180 Days and Work Remotely',
      slug: 'japan-slow-travel-visa-2026',
      description:
          'Japan launches a digital nomad visa program that opens the country to long-term remote workers with surprisingly accessible income requirements.',
      content:
          'Japan has historically maintained some of the world\'s strictest short-stay tourism policies, but the Ministry of Foreign Affairs has announced a "Slow Travel" visa tier effective September 2026 that allows remote workers and digital nomads to live and work in Japan for up to 180 days per calendar year.\n\nApplicants need to demonstrate a minimum income of \$35,000 annually and carry valid health insurance. Unlike similar programs in Portugal or Thailand, there is no initial application fee.\n\nThe program was designed to address Japan\'s demographic challenge: rural areas have seen significant population decline, and the government hopes digital nomads will breathe economic life into underdepopulated towns.\n\nParticipating municipalities are offering heavily subsidized co-working spaces and furnished accommodations in exchange for community engagement commitments — typically just a few hours of volunteering per month.\n\nEarly interest has been enormous. The government\'s application portal saw 400,000 registrations in its first 48 hours.',
      featuredImage:
          'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=800&q=80',
      authorName: 'Kenji Takahashi',
      categoryName: 'Travel',
      categorySlug: 'travel',
      tags: ['Japan', 'Digital Nomad', 'Visa', 'Remote Work'],
      isTrending: true,
      views: 31200,
      readTime: 5,
      likesCount: 2103,
      commentsCount: 187,
      publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),

    // ── LIFESTYLE ──────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_life1',
      title: 'The Minimalist Home: How Owning Less Changed Everything for These Families',
      slug: 'minimalist-home-families-2026',
      description:
          'We spoke to eight families who dramatically downsized their possessions — and every one of them says they\'d never go back.',
      content:
          'The counter-consumption movement has been building for years, but 2026 feels like the year it crossed into the mainstream. Eight families across the US, UK, and Australia agreed to document their transition to radical minimalism.\n\nThe most common observation, reported by seven of the eight families independently, was surprise at how quickly the anxiety lifted. "The house felt lighter," said Laura Mendes, a teacher from Austin who reduced her household\'s possessions from an estimated 4,000 items to 800. "And then I realized I felt lighter."\n\nSeveral families described the experience as surfacing what they actually value. A Portland couple spent months debating which guitars to keep and discovered that the debates revealed more about their priorities than any therapy session had.\n\nPractical benefits were significant: the average family reported saving \$740 per month after decluttering, primarily from stopped impulse purchases and reduced storage costs.\n\nThe hardest category, uniformly, was children\'s toys. The easiest was kitchen gadgets — 70% of which, every family reported, they had never once used.',
      featuredImage:
          'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800&q=80',
      authorName: 'Olivia Grant',
      categoryName: 'Lifestyle',
      categorySlug: 'lifestyle',
      tags: ['Minimalism', 'Home', 'Lifestyle', 'Wellness'],
      isFeatured: true,
      views: 12300,
      readTime: 7,
      likesCount: 876,
      commentsCount: 92,
      publishedAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    ArticleModel(
      id: 's_life2',
      title: 'What Happens to Your Brain After 30 Days Without Social Media',
      slug: 'brain-30-days-no-social-media',
      description:
          'Neuroscientists tracked 200 volunteers who went social-media-free for a month. The before-and-after brain scans are remarkable.',
      content:
          'A collaboration between Oxford University and the Max Planck Institute recruited 200 adults aged 22-45 for a 30-day social media abstention study, with fMRI brain scans conducted before, during, and after the experiment.\n\nThe findings, published in Nature Human Behaviour, showed measurable changes in prefrontal cortex activity within just 10 days. The region associated with attention span and impulse control demonstrated increased activation, while the amygdala — associated with anxiety responses — showed reduced baseline activation.\n\nParticipants\' self-reported focus improved by an average of 38%. Sleep duration increased by 22 minutes per night. Social anxiety scores fell across all age groups.\n\nThe most cited challenge was the first 72 hours, which participants described with language typically used for substance withdrawal: restlessness, phantom phone-checking, irritability.\n\nAfter day 10, however, the dominant reported emotion was relief. "The brain is far more plastic than we give it credit for," said Dr. Adam Hayes. "Four weeks of changed behavior produces changes that are visible on a scan."',
      featuredImage:
          'https://images.unsplash.com/photo-1611162617474-5b21e879e113?w=800&q=80',
      authorName: 'Dr. Adam Hayes',
      categoryName: 'Lifestyle',
      categorySlug: 'lifestyle',
      tags: ['Digital Detox', 'Mental Health', 'Brain', 'Wellness'],
      isTrending: true,
      views: 19400,
      readTime: 7,
      likesCount: 1423,
      commentsCount: 134,
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),

    // ── SPORTS ─────────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_sport1',
      title: 'World Cup 2026: Every Host City, Stadium, and Everything You Need to Know',
      slug: 'world-cup-2026-complete-guide',
      description:
          'The biggest World Cup in history spans three countries and 16 cities. Here\'s your definitive guide to the tournament, the venues, and the favorites.',
      content:
          'The 2026 FIFA World Cup — the largest in the event\'s 96-year history — kicks off on June 11 with the United States, Canada, and Mexico sharing hosting duties across 16 cities and 12 purpose-built or renovated stadiums.\n\nWith 48 teams competing for the first time (up from 32), the group stage features 104 matches before the knockout rounds begin. The final will be held at MetLife Stadium in East Rutherford, New Jersey, on July 19.\n\nFavorites according to current odds: France (2.8-1), Brazil (3.5-1), and England (4.0-1). Surprise picks include Morocco, whose 2022 run to the semi-finals has been backed by significant investment in youth development.\n\nTicket packages for the final range from \$3,200 to \$22,000 through official channels. The Fan Festival in New York\'s Central Park opens June 10 with free admission and live entertainment from 42 artists over 40 days.\n\nBroadcast rights include a new streaming deal with Amazon Prime Video that will carry 32 matches exclusively.',
      featuredImage:
          'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=800&q=80',
      authorName: 'Carlos Fernandez',
      categoryName: 'Sports',
      categorySlug: 'sports',
      tags: ['World Cup', 'FIFA', 'Soccer', 'Sports'],
      isFeatured: true,
      isTrending: true,
      views: 38700,
      readTime: 9,
      likesCount: 2890,
      commentsCount: 341,
      publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ArticleModel(
      id: 's_sport2',
      title: 'NBA Finals 2026: The Championship Showdown That Has Everyone Talking',
      slug: 'nba-finals-2026-preview',
      description:
          'Golden State Warriors vs Boston Celtics — two dynasties built differently arrive at the same destination. Who wins the series?',
      content:
          'For only the second time in NBA history, the Warriors and Celtics meet in the Finals with both franchises riding 25+ win streaks. The matchup has split analysts 52-48 in Boston\'s favor, making it the tightest projected Finals in a decade.\n\nGolden State\'s Steph Curry — 38 years old and still the most efficient scorer in the league — enters averaging 31.4 points in the playoffs, higher than his career postseason average. His supporting cast has evolved entirely since the dynasty\'s first run, with Bronny James providing the athletic upside Curry never needed until now.\n\nBoston counters with the league\'s best defense and Jaylen Brown, who has arguably been the best player in the Eastern Conference all season. The Celtics\' bench depth is genuinely superior — a factor that often decides series that go to seven games.\n\n"Neither team has a weakness you can exploit consistently," said ESPN analyst Jeff Van Gundy. "So it comes down to who makes fewer mistakes in the last two minutes of close games. And that\'s Curry."',
      featuredImage:
          'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800&q=80',
      authorName: 'Marcus Reed',
      categoryName: 'Sports',
      categorySlug: 'sports',
      tags: ['NBA', 'Basketball', 'Warriors', 'Celtics'],
      isTrending: true,
      views: 22100,
      readTime: 7,
      likesCount: 1345,
      commentsCount: 188,
      publishedAt: DateTime.now().subtract(const Duration(hours: 9)),
    ),
    ArticleModel(
      id: 's_sport3',
      title: 'Olympic Paris Legacy: How the 2024 Games Transformed an Entire City',
      slug: 'paris-olympics-2024-legacy',
      description:
          'Two years on, researchers assess what the Paris Olympics actually delivered — the triumphs, the infrastructure wins, and the lessons for LA 2028.',
      content:
          'Two years after the closing ceremony of the Paris 2024 Olympics, a comprehensive assessment by the Institut Paris Région reveals a more complex legacy than either boosters or critics predicted.\n\nOn the positive side: the Seine River, cleaned up for the Olympic swim events after decades of toxic pollution, has maintained water quality improvements. Over 4 million Parisians now swim or kayak in the river regularly — something unimaginable in 2020.\n\nPublic transport investment delivered a decade ahead of schedule, with the Grand Paris Express metro extension connecting previously isolated banlieues to the city center in under 20 minutes. Property values in connected neighborhoods rose 18%.\n\nThe Olympic Village, converted to 6,000 apartments, is now home to a diverse mixed-income community — a rare outcome for such developments. Paris did this by requiring a mandatory affordability covenant as part of land transfer agreements.\n\nLessons for Los Angeles: the strongest recommendations center on post-Games usage agreements signed before a single shovel breaks ground.',
      featuredImage:
          'https://images.unsplash.com/photo-1523906834658-6e24ef2386f9?w=800&q=80',
      authorName: 'Sophie Bernard',
      categoryName: 'Sports',
      categorySlug: 'sports',
      tags: ['Olympics', 'Paris', 'Legacy', 'Sports'],
      views: 9800,
      readTime: 8,
      likesCount: 432,
      commentsCount: 56,
      publishedAt: DateTime.now().subtract(const Duration(days: 6)),
    ),

    // ── ENTERTAINMENT ──────────────────────────────────────────────────────
    ArticleModel(
      id: 's_ent1',
      title: 'Oscars 2026: Complete Winners List and the Night\'s Most Memorable Moments',
      slug: 'oscars-2026-complete-winners',
      description:
          'From the emotional Best Picture announcement to a standing ovation that lasted six minutes, here\'s everything from the 98th Academy Awards.',
      content:
          'The 98th Academy Awards delivered one of the most emotionally charged ceremonies in recent memory, culminating in a Best Picture win for "The Long Return," a Korean-American co-production about an adopted child\'s search for her birth family.\n\nBest Director went to Celine Song, who became only the third woman in Oscar history to claim the honor. Her 11-minute acceptance speech, delivered half in English and half in Korean, drew the evening\'s longest standing ovation.\n\nActing categories: Leonardo DiCaprio claimed his second statue for "Borrowed Time," a sweeping drama about a jazz musician\'s final tour. "I promise I won\'t make you wait another decade," he quipped.\n\nLupita Nyong\'o won Best Actress for the psychological thriller "Mirror House" — a win that prompted critics to reassess a film that had been overlooked at earlier awards ceremonies.\n\nThe evening\'s most discussed moment: a surprise musical performance by Billie Eilish and Jon Batiste, whose spontaneous harmonization reduced the auditorium to near-silence. The Academy confirmed record viewership of 34 million in the United States.',
      featuredImage:
          'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=800&q=80',
      authorName: 'Isabella Voss',
      categoryName: 'Entertainment',
      categorySlug: 'entertainment',
      tags: ['Oscars', 'Movies', 'Awards', 'Hollywood'],
      isFeatured: true,
      isTrending: true,
      views: 35400,
      readTime: 6,
      likesCount: 2210,
      commentsCount: 267,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ArticleModel(
      id: 's_ent2',
      title: 'Streaming Wars 2026: Netflix at 380 Million as Disney+ Pivots to Quality',
      slug: 'streaming-wars-2026-report',
      description:
          'Annual streaming report reveals Netflix\'s dominance while Disney+ restructures around fewer, far more expensive original productions.',
      content:
          'The streaming industry\'s competitive dynamics shifted significantly in Q1 2026 as Netflix reported 380 million subscribers — a 12% year-over-year gain driven by password-sharing enforcement and the ad-supported tier, which now accounts for 45% of new sign-ups.\n\nDisney+ countered not with subscriber numbers but with a strategic announcement: the platform will reduce its original content volume by 35% while doubling per-project budgets. The first result of this pivot, a six-episode event series set in the Star Wars universe with a reported \$400 million budget, premieres in August.\n\nApple TV+ remains the industry\'s critical darling with the lowest subscriber count (estimated 48 million) but the highest per-show awards yield. Its drama "The Undoing of Theron" has been renewed for five seasons before season two has aired.\n\nThe surprise of the year: YouTube Premium has surpassed Amazon Prime Video in time-spent metrics among the 18-34 demographic, primarily through creator-produced long-form content.',
      featuredImage:
          'https://images.unsplash.com/photo-1574375927938-d5a98e8ffe85?w=800&q=80',
      authorName: 'Tyler Brooks',
      categoryName: 'Entertainment',
      categorySlug: 'entertainment',
      tags: ['Netflix', 'Streaming', 'Disney', 'TV'],
      isTrending: true,
      views: 17800,
      readTime: 6,
      likesCount: 634,
      commentsCount: 91,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),

    // ── FASHION ────────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_fashion1',
      title: 'Paris Fashion Week 2026: The Trends That Will Define the Next Two Years',
      slug: 'paris-fashion-week-2026-trends',
      description:
          'From sculptural shoulders to biodegradable luxury fabrics, the Spring 2026 collections revealed where fashion is actually going.',
      content:
          'Paris Fashion Week Spring 2026 was less a show of clothes and more an argument about identity. Across 68 shows in five days, designers collectively pushed back against the exhausting churn of microtrends and proposed something riskier: permanence.\n\nDior\'s Maria Grazia Chiuri opened the week with a collection entirely constructed from deadstock fabric — materials that would have otherwise been incinerated. The pieces were impeccably tailored and deliberately timeless. "Luxury should mean something lasts," Chiuri said backstage.\n\nThe sculptural shoulder returned in force at Balenciaga, Valentino, and Saint Laurent, though this iteration is softer than the power-shoulder of the 1980s — more architectural than aggressive.\n\nColor story of the season: deep ochre, ice blue, and what editors are calling "digital lavender" — a muted purple that photographs beautifully across all screen types and has been dominant in 2026 social aesthetics.\n\nThe most commercially significant development: three major houses debuted near-identical silhouettes within 48 hours of each other, suggesting the industry\'s collective intelligence is converging on a single mood after years of fragmentation.',
      featuredImage:
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
      authorName: 'Céline Dubois',
      categoryName: 'Fashion',
      categorySlug: 'fashion',
      tags: ['Fashion', 'Paris', 'Trends', 'Style'],
      isFeatured: true,
      isTrending: true,
      views: 21300,
      readTime: 8,
      likesCount: 1876,
      commentsCount: 143,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ArticleModel(
      id: 's_fashion2',
      title: 'Sustainable Fashion Is No Longer Optional: The Brands Leading the Shift',
      slug: 'sustainable-fashion-brands-2026',
      description:
          'Consumer pressure and new EU regulations are forcing the industry to change. These 12 brands are ahead of the curve — and profiting from it.',
      content:
          'The EU\'s Digital Product Passport regulation, which took effect in January 2026, requires every garment sold in Europe to carry a scannable tag revealing its full supply chain, carbon footprint, and repair history. The fashion industry initially lobbied furiously against it. Now, several brands are treating it as a marketing asset.\n\nPatagonia — the template most brands are trying to copy — reports that its "Worn Wear" repair program has serviced over 2 million garments since 2010. New entrants are scaling similar models: Vestiaire Collective\'s B2B platform now handles authenticated resale for 140 brands, with luxury houses seeing resale as an acquisition channel for younger customers.\n\nOn the materials side, Mylo (mushroom-derived leather), Bolt Threads\' silk alternatives, and recycled ocean plastic have moved from experimental to production-scale.\n\n"The brands that resisted are now paying a premium to catch up," said Maxine Bédat, director of the New Standard Institute. "Sustainability is now table stakes, not differentiation."',
      featuredImage:
          'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80',
      authorName: 'Hannah Lee',
      categoryName: 'Fashion',
      categorySlug: 'fashion',
      tags: ['Sustainable', 'Fashion', 'Environment', 'Style'],
      views: 13400,
      readTime: 7,
      likesCount: 934,
      commentsCount: 78,
      publishedAt: DateTime.now().subtract(const Duration(days: 4)),
    ),

    // ── FOOD ───────────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_food1',
      title: 'The World\'s 50 Best Restaurants 2026: Our Complete Annual Guide',
      slug: 'worlds-50-best-restaurants-2026',
      description:
          'From Copenhagen to Mexico City, the definitive annual ranking of the restaurants that are redefining what it means to eat well in 2026.',
      content:
          'The World\'s 50 Best Restaurants list for 2026 was announced in London last week, and for the first time in the ranking\'s 24-year history, a restaurant outside Europe and North America claims the top spot.\n\nAtom, in Mexico City\'s Roma Norte neighborhood, earned #1 through chef Eduardo García\'s "living landscape" tasting menu, which changes daily based on what foragers bring to the kitchen that morning. The 22-seat restaurant operates with no printed menu and no written recipes. Every meal is a performance of improvisation — and a 14-month waiting list confirms diners are willing to commit to the uncertainty.\n\nNoma\'s Fermentation Lab in Copenhagen held at #2 with its innovative fermentation research program that regularly introduces flavors no existing vocabulary can accurately describe.\n\nThe Americas showed unprecedented strength: 11 restaurants from Latin America appeared in the top 50, including three from Peru and two from Colombia, reflecting the region\'s investment in indigenous ingredients and technique.',
      featuredImage:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800&q=80',
      authorName: 'Pierre Leclerc',
      categoryName: 'Food',
      categorySlug: 'food',
      tags: ['Restaurants', 'Food', 'Dining', 'Cuisine'],
      isFeatured: true,
      isTrending: true,
      views: 29700,
      readTime: 10,
      likesCount: 2134,
      commentsCount: 289,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ArticleModel(
      id: 's_food2',
      title: 'Lab-Grown Meat Hits Supermarket Shelves in 30 Countries',
      slug: 'lab-grown-meat-supermarkets-2026',
      description:
          'Cultivated chicken and beef are now priced competitively with conventional meat in 30 markets after regulatory approvals accelerated globally.',
      content:
          'The long-predicted arrival of cultivated meat in mainstream retail has finally happened. Following the US FDA\'s landmark approval and subsequent regulatory clearances across the EU, UK, Singapore, and 26 additional markets, cultivated chicken and beef are now available in major supermarket chains worldwide.\n\nThe price parity argument — long the industry\'s biggest barrier — has been cracked. Upside Foods\' cultivated chicken breast now retails at \$8.99 per pound in the US, compared to \$7.40 for conventional organic chicken.\n\nEnvironmental metrics are the industry\'s strongest selling point: cultivated production uses 95% less land, 78% less water, and generates 92% fewer greenhouse gas emissions than conventional livestock farming.\n\nChefs at several Michelin-starred restaurants have begun incorporating cultivated proteins into tasting menus, providing the credibility boost the sector has been seeking for years.\n\nConsumer response has been cautious but measurably positive. Tastings at Whole Foods locations found 72% of participants rated cultivated products "good" or "excellent" for flavor and texture.',
      featuredImage:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800&q=80',
      authorName: 'Sofia Martins',
      categoryName: 'Food',
      categorySlug: 'food',
      tags: ['Food', 'Technology', 'Sustainability', 'Innovation'],
      isTrending: true,
      views: 16900,
      readTime: 6,
      likesCount: 789,
      commentsCount: 201,
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ArticleModel(
      id: 's_food3',
      title: 'The Mediterranean Diet Is Still the Gold Standard — Here\'s Why',
      slug: 'mediterranean-diet-gold-standard',
      description:
          'After three decades of research and dozens of competing dietary theories, the science keeps returning to the same conclusion: the Mediterranean diet wins.',
      content:
          'A 30-year follow-up study tracking 120,000 adults across seven countries has reaffirmed what nutritional science has been building toward for decades: the Mediterranean dietary pattern is associated with the lowest rates of cardiovascular disease, cognitive decline, type 2 diabetes, and several cancers of any eating pattern studied at scale.\n\nThe study, the largest and longest of its kind, found that adherence to a Mediterranean diet was associated with a 28% lower all-cause mortality risk compared to typical Western dietary patterns — even after controlling for exercise, smoking, and socioeconomic status.\n\nKey components: olive oil as the primary fat source, high vegetable and legume intake, moderate fish consumption (2-3 times weekly), low red meat, and social eating — the ritualistic, unhurried sharing of meals that researchers are increasingly convinced plays a biological role in health outcomes, not merely a cultural one.\n\nThe most recent innovation in Mediterranean research involves identifying which specific components drive which outcomes: polyphenols in olive oil for cardiovascular protection; fermented dairy (yogurt, aged cheeses) for gut microbiome health; oily fish for cognitive preservation.',
      featuredImage:
          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=800&q=80',
      authorName: 'Dr. Carla Russo',
      categoryName: 'Food',
      categorySlug: 'food',
      tags: ['Diet', 'Nutrition', 'Health', 'Wellness'],
      views: 8900,
      readTime: 8,
      likesCount: 512,
      commentsCount: 44,
      publishedAt: DateTime.now().subtract(const Duration(days: 7)),
    ),

    // ── EDUCATION ──────────────────────────────────────────────────────────
    ArticleModel(
      id: 's_edu1',
      title: 'AI in Classrooms: How Personalized Learning Is Transforming Education',
      slug: 'ai-classrooms-personalized-learning',
      description:
          'Schools using AI tutoring systems are reporting dramatic improvements in student outcomes. We visit three pioneering schools to see what\'s actually happening.',
      content:
          'Three years after Khan Academy\'s Khanmigo launched and two years after Google Classroom\'s AI Tutor entered beta, the evidence is in: personalized AI instruction measurably improves learning outcomes — but only when implemented with care.\n\nAt Lincoln Elementary School in Chicago\'s North Side, math scores have risen 34% over two years since the school adopted an AI-personalized curriculum for grades 3-6. The system assesses each student\'s current mastery daily and adjusts the following day\'s lesson plan accordingly. Teachers spend less time on direct instruction and more on facilitation and emotional support.\n\n"The machine is better at knowing exactly what each kid needs to practice next," said principal Rosa Delgado. "I\'m better at knowing when a kid is having a hard day at home and needs something else entirely."\n\nThe risk, researchers warn, is screen fatigue and algorithmic narrowing — systems optimizing for test scores may suppress creative, divergent thinking. Schools that have seen the best results pair AI instruction with significant increases in project-based, collaborative work.',
      featuredImage:
          'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=800&q=80',
      authorName: 'Dr. Angela Morris',
      categoryName: 'Education',
      categorySlug: 'education',
      tags: ['Education', 'AI', 'Schools', 'Learning'],
      isFeatured: true,
      views: 12800,
      readTime: 8,
      likesCount: 743,
      commentsCount: 67,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ArticleModel(
      id: 's_edu2',
      title: 'Student Debt Forgiveness: The Complete Guide to Every New Relief Program',
      slug: 'student-debt-forgiveness-2026',
      description:
          'Federal and state programs now available to more than 20 million borrowers — with income thresholds, deadlines, and step-by-step application guides.',
      content:
          'Navigating student loan relief has never been more complex — or more rewarding for those who understand the landscape. Here is a comprehensive breakdown of every active program as of June 2026.\n\nPSLF (Public Service Loan Forgiveness) has been dramatically expanded. The definition of "qualifying employer" now includes nonprofit organizations with fewer than 500 employees, small government contractors, and teachers in Title I schools regardless of subject. Approximately 4.5 million new borrowers now qualify.\n\nThe SAVE (Saving on a Valuable Education) plan caps monthly payments at 5% of discretionary income for undergraduate loans, down from 10% under previous plans. Borrowers making under \$32,800 annually owe \$0 per month while their interest does not accrue.\n\nState-level programs are now available in 38 states. The most generous: Massachusetts (full forgiveness for STEM graduates who work in-state for 5 years), New York (50% forgiveness for healthcare workers in underserved areas).\n\nThe application process for all federal programs has been consolidated into StudentAid.gov, with 20-minute estimated completion times.',
      featuredImage:
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=80',
      authorName: 'Jennifer Walsh',
      categoryName: 'Education',
      categorySlug: 'education',
      tags: ['Student Loans', 'Finance', 'Policy', 'College'],
      isTrending: true,
      views: 9700,
      readTime: 10,
      likesCount: 567,
      commentsCount: 134,
      publishedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),

    // ── POLITICS (breaking) ────────────────────────────────────────────────
    ArticleModel(
      id: 's_pol1',
      title: 'Global Climate Summit: Nations Sign Historic 1.5°C Commitment Accord',
      slug: 'climate-summit-1-5-degree-accord',
      description:
          'In what negotiators call the most consequential climate agreement since Paris, 196 nations commit to legally binding emissions targets with real enforcement.',
      content:
          'The Geneva Climate Accord, signed today by representatives of 196 nations, introduces the first truly enforceable international climate framework. Unlike the Paris Agreement\'s voluntary targets, the new accord includes binding annual reporting, independent verification, and financial penalties for non-compliance.\n\nThe central commitment: all signatories must reduce emissions to net-zero by 2045, with interim targets of 45% reduction by 2030 and 70% by 2038, measured against 1990 baseline levels.\n\nThe most contentious negotiation involved developing nations, who successfully secured a \$300 billion annual climate finance commitment from wealthy countries — three times the previous pledge and structured as grants rather than loans.\n\nChina, historically resistant to binding frameworks, signed after negotiations that added a "technology transfer" provision requiring advanced economies to license clean energy patents at reduced royalty rates.\n\n"This is the moment historians will point to," said UN Secretary-General António Guterres. "Not because every problem is solved, but because we finally agreed that they must be."',
      featuredImage:
          'https://images.unsplash.com/photo-1529107386315-e1a2ed48a620?w=800&q=80',
      authorName: 'Alexandra Reid',
      categoryName: 'Politics',
      categorySlug: 'politics',
      tags: ['Climate', 'Politics', 'Environment', 'Global'],
      isFeatured: true,
      isBreaking: true,
      views: 18600,
      readTime: 7,
      likesCount: 1234,
      commentsCount: 290,
      publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  // ── Filtered lists ─────────────────────────────────────────────────────
  static List<ArticleModel> get featured =>
      articles.where((a) => a.isFeatured).take(6).toList();

  static List<ArticleModel> get trending =>
      articles.where((a) => a.isTrending).take(8).toList();

  static List<ArticleModel> get breaking =>
      articles.where((a) => a.isBreaking).take(5).toList();

  static List<ArticleModel> get mostRead {
    final list = List<ArticleModel>.from(articles);
    list.sort((a, b) => b.views.compareTo(a.views));
    return list.take(6).toList();
  }

  static List<ArticleModel> get editorsPicks =>
      articles.where((a) => a.likesCount > 800).take(4).toList();

  static List<ArticleModel> get recentlyPublished {
    final list = List<ArticleModel>.from(articles);
    list.sort((a, b) => b.displayDate.compareTo(a.displayDate));
    return list.take(6).toList();
  }

  static List<ArticleModel> byCategory(String slug) => slug.isEmpty
      ? articles
      : articles.where((a) => a.categorySlug == slug).toList();

  // ── Categories ─────────────────────────────────────────────────────────
  static const List<CategoryModel> categories = [
    CategoryModel(id: 'c_tech', name: 'Technology', slug: 'technology', description: 'Latest in tech & innovation', color: '#F59E0B', icon: 'computer', articleCount: 3),
    CategoryModel(id: 'c_biz', name: 'Business', slug: 'business', description: 'Economy, markets & enterprise', color: '#14B8A6', icon: 'business', articleCount: 3),
    CategoryModel(id: 'c_health', name: 'Health', slug: 'health', description: 'Health, fitness & wellness', color: '#EC4899', icon: 'health_and_safety', articleCount: 3),
    CategoryModel(id: 'c_travel', name: 'Travel', slug: 'travel', description: 'Destinations & adventures', color: '#3B82F6', icon: 'flight', articleCount: 2),
    CategoryModel(id: 'c_life', name: 'Lifestyle', slug: 'lifestyle', description: 'Life, culture & society', color: '#8B5CF6', icon: 'spa', articleCount: 2),
    CategoryModel(id: 'c_sport', name: 'Sports', slug: 'sports', description: 'Games, scores & athletes', color: '#10B981', icon: 'sports_soccer', articleCount: 3),
    CategoryModel(id: 'c_ent', name: 'Entertainment', slug: 'entertainment', description: 'Movies, music & pop culture', color: '#F97316', icon: 'movie', articleCount: 2),
    CategoryModel(id: 'c_fashion', name: 'Fashion', slug: 'fashion', description: 'Trends, style & design', color: '#EF4444', icon: 'checkroom', articleCount: 2),
    CategoryModel(id: 'c_food', name: 'Food', slug: 'food', description: 'Cuisine, recipes & dining', color: '#D97706', icon: 'restaurant', articleCount: 3),
    CategoryModel(id: 'c_edu', name: 'Education', slug: 'education', description: 'Learning, schools & research', color: '#06B6D4', icon: 'school', articleCount: 2),
    CategoryModel(id: 'c_pol', name: 'Politics', slug: 'politics', description: 'Policy, government & world', color: '#DC2626', icon: 'gavel', articleCount: 1),
  ];

  // ── Featured authors ───────────────────────────────────────────────────
  static const List<Map<String, String>> featuredAuthors = [
    {'name': 'Sarah Chen', 'role': 'Tech Editor', 'avatar': 'SC', 'color': '#F59E0B'},
    {'name': 'Carlos Fernandez', 'role': 'Sports Writer', 'avatar': 'CF', 'color': '#10B981'},
    {'name': 'Dr. Emily Torres', 'role': 'Health Correspondent', 'avatar': 'ET', 'color': '#EC4899'},
    {'name': 'Nina Santos', 'role': 'Travel Editor', 'avatar': 'NS', 'color': '#3B82F6'},
    {'name': 'Céline Dubois', 'role': 'Fashion Director', 'avatar': 'CD', 'color': '#EF4444'},
    {'name': 'Pierre Leclerc', 'role': 'Food Critic', 'avatar': 'PL', 'color': '#D97706'},
  ];

  // ── Reader testimonials ────────────────────────────────────────────────
  static const List<Map<String, String>> testimonials = [
    {
      'quote': 'The Magazine has completely changed how I stay informed. The depth of analysis here is unmatched by any other source I read.',
      'author': 'Michael T.',
      'role': 'Product Manager, San Francisco',
    },
    {
      'quote': 'I look forward to opening this app every morning. The curation is excellent and the writing quality is genuinely impressive.',
      'author': 'Priya R.',
      'role': 'Researcher, London',
    },
    {
      'quote': 'Finally a magazine that covers everything I care about — tech, travel, and food — without feeling scattered. The editorial voice is consistent and smart.',
      'author': 'James K.',
      'role': 'Entrepreneur, New York',
    },
  ];
}
