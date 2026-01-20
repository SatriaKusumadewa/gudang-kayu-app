import { WoodTransaction } from "../models/WoodTransaction.js";
import { Wood } from "../models/Wood.js";

export const getWoodSummary = async (req, res) => {
  try {
    const summary = await WoodTransaction.aggregate([
      {
        $group: {
          _id: { wood: "$wood", type: "$type" },
          totalQty: { $sum: "$qty" },
        },
      },
      {
        $group: {
          _id: "$_id.wood",
          totals: {
            $push: { type: "$_id.type", qty: "$totalQty" },
          },
        },
      },
    ]);

    const woods = await Wood.find().lean();

    const result = woods.map((wood) => {
      const trx = summary.find((s) => String(s._id) === String(wood._id));

      const getTotal = (type) =>
        trx?.totals.find((t) => t.type === type)?.qty || 0;

      return {
        _id: wood._id,
        code: wood.code,
        name: wood.name,
        type: wood.type,             // ✅ tambah
        unit: wood.unit,
        stock: wood.stock,

        damagedStock: wood.damagedStock || 0, // ✅ penting untuk dashboard

        totalIn: getTotal("IN"),
        totalOut: getTotal("OUT"),
        totalDamage: getTotal("DAMAGE"),
      };
    });

    res.status(200).json({ success: true, data: result });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
