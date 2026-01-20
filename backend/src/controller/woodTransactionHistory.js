import { WoodTransaction } from "../models/WoodTransaction.js";

// export const getTransactionHistory = async (req, res) => {
//   try {
//     const history = await WoodTransaction.find()
//       .populate("wood", "code name type unit")
//       .sort({ createdAt: -1 });

//     res.status(200).json({
//       success: true,
//       data: history,
//     });
//   } catch (error) {
//     res.status(500).json({ message: error.message });
//   }
// };

export const getTransactionHistory = async (req, res) => {
  try {
    const { code } = req.query;

    const filter = {};
    if (code) filter.code = code;

    const history = await WoodTransaction.find(filter)
      .populate("wood", "code name type unit")
      .sort({ createdAt: -1 });

    res.status(200).json({ success: true, data: history });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};


export const getTransactionReceipt = async (req, res) => {
  try {
    const trx = await WoodTransaction.findOne({
      transactionCode: req.params.code,
    }).populate("wood");

    if (!trx)
      return res.status(404).json({ message: "Transaksi tidak ditemukan" });

    res.status(200).json({
      success: true,
      receipt: {
        transactionCode: trx.transactionCode,
        date: trx.createdAt,
        wood: trx.wood.name,
        type: trx.type,
        qty: trx.qty,
        stockBefore: trx.stockBefore,
        stockAfter: trx.stockAfter,
        note: trx.note,
      },
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};
