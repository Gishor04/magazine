const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    username: { type: String, required: true, trim: true, minlength: 3, maxlength: 30 },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    password: { type: String, required: true, minlength: 6 },
    role: { type: String, enum: ['member', 'admin'], default: 'member' },
    avatar: { type: String, default: '' },
    bio: { type: String, default: '', maxlength: 500 },
    phone: { type: String, default: '' },
    website: { type: String, default: '' },
    location: { type: String, default: '' },
    status: { type: String, enum: ['active', 'suspended', 'inactive'], default: 'active' },
    isEmailVerified: { type: Boolean, default: false },
    isNewsletterSubscribed: { type: Boolean, default: false },
    bookmarks: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Article' }],
    postBookmarks: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Post' }],
    likedArticles: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Article' }],
    interests: [{ type: String }],
    readingHistory: [
      {
        article: { type: mongoose.Schema.Types.ObjectId, ref: 'Article' },
        readAt: { type: Date, default: Date.now },
      },
    ],
    loginHistory: [
      {
        ip: String,
        userAgent: String,
        loginAt: { type: Date, default: Date.now },
      },
    ],
    lastLogin: { type: Date },
    resetPasswordToken: String,
    resetPasswordExpires: Date,
    socialLinks: {
      twitter: { type: String, default: '' },
      instagram: { type: String, default: '' },
      linkedin: { type: String, default: '' },
      facebook: { type: String, default: '' },
    },
    notificationSettings: {
      emailNotifications: { type: Boolean, default: true },
      pushNotifications: { type: Boolean, default: true },
      newsletter: { type: Boolean, default: false },
    },
  },
  { timestamps: true }
);

userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 12);
  next();
});

userSchema.methods.comparePassword = async function (candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

userSchema.methods.toPublicJSON = function () {
  const obj = this.toObject();
  delete obj.password;
  delete obj.resetPasswordToken;
  delete obj.resetPasswordExpires;
  delete obj.loginHistory;
  return obj;
};

module.exports = mongoose.model('User', userSchema);
