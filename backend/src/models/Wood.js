import mongoose from "mongoose";

const WoodSchema = new mongoose.Schema(
  {
    code: { type: String, unique: true },
    name: String,
    type: String,
    unit: String,
    stock: {
      type: Number,
      default: 0,
    },
    damagedStock: { type: Number, default: 0 },
  },
  { timestamps: true }
);

export const Wood = mongoose.model("Wood", WoodSchema);
