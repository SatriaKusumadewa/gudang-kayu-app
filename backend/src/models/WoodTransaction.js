import mongoose from "mongoose";

const WoodTransactionSchema = new mongoose.Schema(
  {
    wood: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Wood",
      required: true,
    },
    code: String, // code kayu (backup jika relasi hilang)
    type: {
      type: String,
      enum: ["IN", "OUT", "DAMAGE"],
      required: true,
    },
    qty: {
      type: Number,
      required: true,
    },
    stockBefore: Number,
    stockAfter: Number,
    note: String,
    transactionCode: {
      type: String,
      unique: true,
    },
  },
  { timestamps: true }
);

export const WoodTransaction = mongoose.model(
  "WoodTransaction",
  WoodTransactionSchema
);
