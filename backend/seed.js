require('dotenv').config();
const mongoose = require('mongoose');
const User = require('./models/User');
const Article = require('./models/Article');
const Category = require('./models/Category');
const Notification = require('./models/Notification');

const UNSPLASH = {
  technology: 'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=800',
  business: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
  health: 'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800',
  travel: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
  lifestyle: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=800',
  sports: 'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=800',
  entertainment: 'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=800',
  fashion: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
  food: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
  education: 'https://images.unsplash.com/photo-1509062522246-3755977927d7?w=800',
  politics: 'https://images.unsplash.com/photo-1529107386315-e1a2ed48a620?w=800',
  crime: 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=800',
};

const CATEGORIES = [
  { name: 'Technology', slug: 'technology', description: 'Tech news and innovations', color: '#F59E0B', icon: 'computer', order: 1 },
  { name: 'Business', slug: 'business', description: 'Business and economy news', color: '#14B8A6', icon: 'business', order: 2 },
  { name: 'Health', slug: 'health', description: 'Health and wellness news', color: '#EC4899', icon: 'health_and_safety', order: 3 },
  { name: 'Travel', slug: 'travel', description: 'Destinations and adventures', color: '#3B82F6', icon: 'flight', order: 4 },
  { name: 'Lifestyle', slug: 'lifestyle', description: 'Life, culture and society', color: '#8B5CF6', icon: 'spa', order: 5 },
  { name: 'Sports', slug: 'sports', description: 'Latest sports news and updates', color: '#10B981', icon: 'sports_soccer', order: 6 },
  { name: 'Entertainment', slug: 'entertainment', description: 'Entertainment and celebrity news', color: '#F97316', icon: 'movie', order: 7 },
  { name: 'Fashion', slug: 'fashion', description: 'Trends, style and design', color: '#EF4444', icon: 'checkroom', order: 8 },
  { name: 'Food', slug: 'food', description: 'Cuisine, recipes and dining', color: '#D97706', icon: 'restaurant', order: 9 },
  { name: 'Education', slug: 'education', description: 'Education news and insights', color: '#06B6D4', icon: 'school', order: 10 },
  { name: 'Politics', slug: 'politics', description: 'Political news and analysis', color: '#DC2626', icon: 'gavel', order: 11 },
  { name: 'Crime', slug: 'crime', description: 'Crime and legal news', color: '#7C3AED', icon: 'security', order: 12 },
];

const RICH_CONTENT = `<h2>Introduction</h2><p>This is a comprehensive article covering all aspects of this important topic. Our editorial team has researched this extensively to bring you the most accurate and up-to-date information available.</p><h2>Key Highlights</h2><p>The main points of this story are significant for several reasons. First, the implications extend across multiple sectors and will affect millions of people. Second, experts from various fields have weighed in with their perspectives.</p><blockquote>"This represents a pivotal moment that we have been anticipating for years. The consequences will be felt for a generation." — Industry Expert</blockquote><h2>Background and Context</h2><p>To understand the full significance of this development, we need to look at the history and context. Over the past decade, we have seen a gradual progression of events leading to this moment.</p><p>The factors at play include economic pressures, technological advancement, changing social dynamics, and policy decisions at the highest levels of government and industry.</p><h2>What Experts Are Saying</h2><p>Leading analysts and subject matter experts have provided their insights on what this means going forward. The consensus suggests that we are at a critical inflection point.</p><h2>Looking Ahead</h2><p>The coming months will be crucial as stakeholders respond to this development. We will continue to monitor the situation and provide updates as they become available.</p>`;

const ARTICLES_TEMPLATE = [
  { categorySlug: 'sports', title: 'World Cup 2026: Everything You Need to Know', description: 'A comprehensive guide to the upcoming FIFA World Cup, including host cities, qualified teams, and schedule details.', isFeatured: true, isTrending: true, views: 15420, readTime: 8 },
  { categorySlug: 'sports', title: 'NBA Finals Preview: Championship Contenders', description: 'Breaking down the top teams competing for the NBA Championship this season with expert analysis.', isTrending: true, views: 8930, readTime: 6 },
  { categorySlug: 'sports', title: 'Olympics 2028: Los Angeles Preparations Underway', description: 'A look at how Los Angeles is preparing to host the 2028 Summer Olympic Games.', views: 4200, readTime: 5 },
  { categorySlug: 'education', title: 'AI Revolution in Classrooms: What Parents Need to Know', description: 'How artificial intelligence is transforming education and what it means for students and parents alike.', isFeatured: true, views: 12300, readTime: 7 },
  { categorySlug: 'education', title: 'Top 10 Universities for Computer Science in 2026', description: 'Our annual ranking of the best computer science programs worldwide, based on research output and employment rates.', isTrending: true, views: 9870, readTime: 5 },
  { categorySlug: 'education', title: 'Student Loan Crisis: New Relief Programs Announced', description: 'Federal government unveils new student loan relief programs targeting millions of borrowers.', views: 6540, readTime: 4 },
  { categorySlug: 'politics', title: 'Global Climate Summit: Nations Pledge Historic Deal', description: 'World leaders reach a landmark agreement on carbon emissions at the annual climate summit.', isFeatured: true, isBreaking: true, views: 18900, readTime: 6 },
  { categorySlug: 'politics', title: 'Election Security: New Measures for 2026 Midterms', description: 'Federal agencies outline comprehensive new security protocols for the upcoming midterm elections.', views: 7650, readTime: 5 },
  { categorySlug: 'politics', title: 'Healthcare Reform Bill Passes Senate Vote', description: 'A major healthcare reform package clears a crucial Senate vote in a closely watched session.', isTrending: true, views: 11200, readTime: 4 },
  { categorySlug: 'crime', title: 'Cybercrime Wave: How to Protect Yourself', description: 'Experts warn of a new wave of sophisticated cyber attacks targeting individuals and small businesses.', isTrending: true, views: 14500, readTime: 6 },
  { categorySlug: 'crime', title: 'Supreme Court Rules on Digital Privacy Rights', description: 'Landmark Supreme Court decision reshapes how law enforcement can access digital data.', isFeatured: true, views: 9200, readTime: 5 },
  { categorySlug: 'crime', title: 'Anti-Fraud Task Force Makes Record Arrests', description: 'Federal task force announces record number of arrests in massive financial fraud investigation.', views: 5600, readTime: 3 },
  { categorySlug: 'technology', title: 'GPT-6 Launched: The Most Advanced AI Yet', description: 'OpenAI unveils its latest language model with unprecedented capabilities in reasoning and creativity.', isFeatured: true, isTrending: true, isBreaking: true, views: 45000, readTime: 8 },
  { categorySlug: 'technology', title: 'Apple Vision Pro 2: Augmented Reality Goes Mainstream', description: 'Apple announces its second-generation mixed reality headset with major improvements at half the price.', isTrending: true, views: 32000, readTime: 6 },
  { categorySlug: 'health', title: 'Breakthrough Cancer Treatment Shows 90% Success Rate', description: 'Researchers announce a revolutionary immunotherapy treatment with remarkable results in clinical trials.', isFeatured: true, isBreaking: true, views: 28000, readTime: 7 },
  { categorySlug: 'health', title: 'Mental Health Crisis: New Resources Available', description: 'Government launches comprehensive new mental health support network with free services nationwide.', isTrending: true, views: 16000, readTime: 5 },
  { categorySlug: 'business', title: 'Stock Market Hits Record High Amid Tech Rally', description: 'Major indices surge to all-time highs driven by strong earnings from technology sector giants.', isFeatured: true, isBreaking: true, views: 22000, readTime: 4 },
  { categorySlug: 'business', title: 'Electric Vehicle Sales Surpass Gas Cars for First Time', description: 'A historic milestone in the automotive industry as EV sales outpace traditional combustion vehicles.', isTrending: true, views: 19000, readTime: 5 },
  { categorySlug: 'entertainment', title: 'Oscars 2026: Complete Winners List', description: 'A full rundown of all the winners from the 98th Academy Awards ceremony.', isFeatured: true, views: 35000, readTime: 5 },
  { categorySlug: 'entertainment', title: 'Streaming Wars: Netflix vs Disney+ 2026 Report', description: 'Annual report on the streaming landscape with subscriber numbers and content strategy analysis.', isTrending: true, views: 18000, readTime: 6 },
  // Travel
  { categorySlug: 'travel', title: 'The 15 Most Breathtaking Hidden Destinations of 2026', description: 'Our travel editors uncovered places the tourist crowds haven\'t found yet — from volcanic lakes in Ethiopia to secret fjords in Greenland.', isFeatured: true, isTrending: true, views: 24500, readTime: 9, authorName: 'Nina Santos' },
  { categorySlug: 'travel', title: 'Japan\'s New Slow Travel Visa Lets You Stay 180 Days', description: 'Japan launches a digital nomad visa program with surprisingly accessible income requirements for remote workers.', isTrending: true, views: 31200, readTime: 5, authorName: 'Kenji Takahashi' },
  { categorySlug: 'travel', title: 'Europe\'s Most Underrated Cities for 2026', description: 'Skip the crowds in Paris and Rome — these European gems offer world-class culture, food, and history at a fraction of the price.', views: 14800, readTime: 7, authorName: 'Sophie Bernard' },
  // Lifestyle
  { categorySlug: 'lifestyle', title: 'The Minimalist Home: How Owning Less Changed Everything', description: 'Eight families who dramatically downsized their possessions share what they gained by letting go.', isFeatured: true, views: 12300, readTime: 7, authorName: 'Olivia Grant' },
  { categorySlug: 'lifestyle', title: 'What Happens to Your Brain After 30 Days Without Social Media', description: 'Neuroscientists tracked 200 volunteers who went social-media-free for a month. The brain scans are remarkable.', isTrending: true, views: 19400, readTime: 7, authorName: 'Dr. Adam Hayes' },
  { categorySlug: 'lifestyle', title: 'The Morning Routines of 10 Highly Successful People', description: 'From 5am cold plunges to journaling rituals, we asked top performers exactly how they start their day.', views: 22100, readTime: 6, authorName: 'James O\'Brien' },
  // Fashion
  { categorySlug: 'fashion', title: 'Paris Fashion Week 2026: The Trends That Will Define the Next Two Years', description: 'From sculptural shoulders to biodegradable luxury fabrics, the Spring 2026 collections revealed where fashion is actually going.', isFeatured: true, isTrending: true, views: 21300, readTime: 8, authorName: 'Céline Dubois' },
  { categorySlug: 'fashion', title: 'Sustainable Fashion Is No Longer Optional: The Brands Leading the Shift', description: 'Consumer pressure and new EU regulations are forcing the industry to change. These 12 brands are ahead of the curve.', views: 13400, readTime: 7, authorName: 'Hannah Lee' },
  { categorySlug: 'fashion', title: 'The Sneaker Industry in 2026: Hype, Resale, and the Future of Footwear', description: 'The global sneaker market hit $200 billion. We investigate what\'s driving demand and where the culture goes next.', isTrending: true, views: 17800, readTime: 6, authorName: 'Tyler Brooks' },
  // Food
  { categorySlug: 'food', title: 'The World\'s 50 Best Restaurants 2026: Our Complete Annual Guide', description: 'From Copenhagen to Mexico City, the definitive annual ranking of the restaurants redefining what it means to eat well.', isFeatured: true, isTrending: true, views: 29700, readTime: 10, authorName: 'Pierre Leclerc' },
  { categorySlug: 'food', title: 'Lab-Grown Meat Hits Supermarket Shelves in 30 Countries', description: 'Cultivated chicken and beef are now priced competitively with conventional meat after global regulatory approvals accelerated.', isTrending: true, views: 16900, readTime: 6, authorName: 'Sofia Martins' },
  { categorySlug: 'food', title: 'The Mediterranean Diet Is Still the Gold Standard — Here\'s Why', description: 'After three decades of research and dozens of competing theories, the science keeps returning to the same conclusion.', views: 8900, readTime: 8, authorName: 'Dr. Carla Russo' },
];

async function seed() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('Connected to MongoDB');

    await Promise.all([
      User.deleteMany({}),
      Article.deleteMany({}),
      Category.deleteMany({}),
      Notification.deleteMany({}),
    ]);
    console.log('Cleared existing data');

    const categories = await Category.insertMany(CATEGORIES);
    const catMap = {};
    categories.forEach(c => { catMap[c.slug] = c; });
    console.log(`Created ${categories.length} categories`);

    const admin = await User.create({
      username: 'Admin',
      email: 'admin@magazine.com',
      password: 'Admin123!',
      role: 'admin',
      bio: 'Platform administrator.',
      status: 'active',
      isEmailVerified: true,
    });

    const members = await User.create([
      { username: 'JohnDoe', email: 'john@example.com', password: 'Member123!', role: 'member', bio: 'Sports enthusiast.', interests: ['sports', 'health'], status: 'active', isEmailVerified: true },
      { username: 'JaneSmith', email: 'jane@example.com', password: 'Member123!', role: 'member', bio: 'Tech writer.', interests: ['technology', 'education'], status: 'active', isEmailVerified: true },
      { username: 'BobJohnson', email: 'bob@example.com', password: 'Member123!', role: 'member', bio: 'Business analyst.', interests: ['business', 'politics'], status: 'active', isEmailVerified: true },
    ]);
    console.log(`Created admin and ${members.length} members`);

    const articleData = ARTICLES_TEMPLATE.map(t => {
      const cat = catMap[t.categorySlug];
      return {
        title: t.title,
        description: t.description,
        content: RICH_CONTENT,
        featuredImage: UNSPLASH[t.categorySlug] || UNSPLASH.sports,
        author: admin._id,
        authorName: t.authorName || 'Editorial Team',
        category: cat._id,
        categoryName: cat.name,
        categorySlug: cat.slug,
        tags: [t.categorySlug, 'trending', '2026'],
        status: 'published',
        isFeatured: t.isFeatured || false,
        isTrending: t.isTrending || false,
        isBreaking: t.isBreaking || false,
        views: t.views || 1000,
        readTime: t.readTime || 5,
        publishedAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000),
        likesCount: Math.floor(Math.random() * 500),
        commentsCount: Math.floor(Math.random() * 50),
      };
    });

    const articles = await Article.insertMany(articleData);
    console.log(`Created ${articles.length} articles`);

    for (const cat of categories) {
      const count = articles.filter(a => a.categorySlug === cat.slug).length;
      await Category.findByIdAndUpdate(cat._id, { articleCount: count });
    }

    const notifData = members.map(m => ({
      user: m._id,
      type: 'announcement',
      title: 'Welcome to Magazine!',
      message: 'Thank you for joining. Explore articles, save bookmarks, and engage with our community.',
      isRead: false,
    }));
    await Notification.insertMany(notifData);

    console.log('\n✅ Database seeded successfully!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('👤 Admin:  admin@magazine.com / Admin123!');
    console.log('👤 Member: john@example.com  / Member123!');
    console.log('👤 Member: jane@example.com  / Member123!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    await mongoose.disconnect();
  } catch (err) {
    console.error('Seed error:', err);
    process.exit(1);
  }
}

seed();
