import express from "express";
import {
  loginAdmin,
  registerAdmin,
  getProfile,
  getLogout,
  putPassword,
} from "../controller/User.js";

import {
  getUsers,
  getUserById,
  updateUser,
  deleteUser,
} from "../controller/User.js";

import { authenticate } from "../middleware/auth.js";
import { isAdmin } from "../middleware/auth.js";

const router = express.Router();

// AUTH
router.post("/login", loginAdmin);
router.post("/register", authenticate, isAdmin, registerAdmin);
router.put("/changepass", authenticate, putPassword);
router.get("/profile", authenticate, getProfile);
router.get("/logout", authenticate, getLogout);

// CRUD USER (ADMIN ONLY)
router.get("/users", authenticate, isAdmin, getUsers);
router.get("/users/:id", authenticate, isAdmin, getUserById);
router.put("/users/:id", authenticate, isAdmin, updateUser);
router.delete("/users/:id", authenticate, isAdmin, deleteUser);

export default router;
