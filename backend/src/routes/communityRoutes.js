const express = require('express');
const router = express.Router();
const communityController = require('../controllers/communityController');
const { authenticate } = require('../middleware/auth');

// Posts
router.get('/posts', authenticate, communityController.getAllPosts);
router.get('/posts/:id', authenticate, communityController.getPostById);
router.post('/posts/create', authenticate, communityController.createPost);
router.post('/posts/:id/comments', authenticate, communityController.addComment);
router.post('/posts/:id/like', authenticate, communityController.toggleLike);
router.post('/posts/:id/report', authenticate, communityController.reportPost);

// Events & Photowalks
router.get('/events', authenticate, communityController.getAllEvents);
router.post('/events', authenticate, communityController.createEvent);
router.get('/events/:id', authenticate, communityController.getEventById);
router.get('/events/:id/registrations', authenticate, communityController.getEventRegistrations);
router.post('/events/:id/register', authenticate, communityController.registerEvent);
router.post('/events/:id/unregister', authenticate, communityController.unregisterEvent);
router.delete('/events/:id/register', authenticate, communityController.unregisterEvent);

module.exports = router;

