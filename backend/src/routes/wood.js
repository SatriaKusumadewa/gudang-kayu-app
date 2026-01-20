import express from "express";
import {
  createWood,
  getWoods,
  getWoodById,
  updateWood,
  deleteWood,
} from "../controller/wood.js";

import {
  woodIn,
  woodOut,
  woodDamage,
} from "../controller/woodTransaction.js";
import {
  getTransactionHistory,
  getTransactionReceipt,
} from "../controller/woodTransactionHistory.js";
import {getWoodSummary } from "../controller/woodTransactionSummary.js";


const router = express.Router();

// ===== CRUD =====
router.get("/wood", getWoods);
router.get("/wood/:id", getWoodById);
router.post("/wood", createWood);
router.put("/wood/:id", updateWood);
router.delete("/wood/:id", deleteWood);

// ===== TRANSAKSI =====
router.post("/wood-in", woodIn);
router.post("/wood-out", woodOut);
router.post("/wood-damage", woodDamage);
router.get("/wood-transactions", getTransactionHistory);
router.get("/wood-transactions/:code", getTransactionReceipt);

router.get("/wood-summary", getWoodSummary);

export default router;