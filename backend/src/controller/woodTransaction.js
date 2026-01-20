import { Wood} from "../models/Wood.js";
import { WoodTransaction } from "../models/WoodTransaction.js";
import { generateTransactionCode } from "../utils/generateTransactionCode.js";

// ================= KAYU MASUK =================
// export const woodIn = async (req, res) => {
//   try {
//     const { code, qty } = req.body;
//     const qtyNumber = Number(qty);

//     if (!code || isNaN(qtyNumber) || qtyNumber <= 0) {
//       return res
//         .status(400)
//         .json({ success: false, message: "code dan qty wajib diisi" });
//     }

//     const wood = await Wood.findOneAndUpdate(
//       { code },
//       { $inc: { stock: qtyNumber } },
//       { new: true }
//     );

//     if (!wood)
//       return res
//         .status(404)
//         .json({ success: false, message: "Kayu tidak ditemukan" });

//     res
//       .status(200)
//       .json({ success: true, message: "Kayu masuk berhasil", data: wood });
//   } catch (error) {
//     res.status(500).json({ success: false, message: error.message });
//   }
// };
export const woodIn = async (req, res) => {
  try {
    const { code, qty, note } = req.body;
    const qtyNumber = Number(qty);

    if (!code || qtyNumber <= 0) {
      return res.status(400).json({ message: "Input tidak valid" });
    }

    const wood = await Wood.findOne({ code });
    if (!wood) return res.status(404).json({ message: "Kayu tidak ditemukan" });

    const stockBefore = wood.stock;
    wood.stock += qtyNumber;
    await wood.save();

    const trx = await WoodTransaction.create({
      wood: wood._id,
      code: wood.code,
      type: "IN",
      qty: qtyNumber,
      stockBefore,
      stockAfter: wood.stock,
      note,
      transactionCode: generateTransactionCode(),
    });

    res.status(200).json({
      success: true,
      message: "Kayu masuk berhasil",
      data: trx,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};


// ================= KAYU KELUAR =================
// export const woodOut = async (req, res) => {
//   try {
//     const { code, qty } = req.body;
//     const qtyNumber = Number(qty);

//     const wood = await Wood.findOneAndUpdate(
//       { code, stock: { $gte: qtyNumber } },
//       { $inc: { stock: -qtyNumber } },
//       { new: true }
//     );

//     if (!wood) {
//       return res
//         .status(400)
//         .json({ success: false, message: "Stok tidak cukup atau kode salah" });
//     }

//     res
//       .status(200)
//       .json({ success: true, message: "Kayu keluar berhasil", data: wood });
//   } catch (error) {
//     res.status(500).json({ success: false, message: error.message });
//   }
// };

export const woodOut = async (req, res) => {
  try {
    const { code, qty, note } = req.body;
    const qtyNumber = Number(qty);

    const wood = await Wood.findOne({ code });
    if (!wood || wood.stock < qtyNumber) {
      return res.status(400).json({ message: "Stok tidak cukup" });
    }

    const stockBefore = wood.stock;
    wood.stock -= qtyNumber;
    await wood.save();

    const trx = await WoodTransaction.create({
      wood: wood._id,
      code: wood.code,
      type: "OUT",
      qty: qtyNumber,
      stockBefore,
      stockAfter: wood.stock,
      note,
      transactionCode: generateTransactionCode(),
    });

    res.status(200).json({
      success: true,
      message: "Kayu keluar berhasil",
      data: trx,
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};


// ================= KAYU RUSAK (FIXED) =================
// export const woodDamage = async (req, res) => {
//   try {
//     const code = String(req.body.code).trim();
//     const qtyNumber = parseInt(req.body.qty);

//     if (!code || isNaN(qtyNumber) || qtyNumber <= 0) {
//       return res
//         .status(400)
//         .json({ success: false, message: "Input tidak valid" });
//     }

//     // Cari dulu datanya untuk melihat kondisi awal
//     const beforeUpdate = await Wood.findOne({ code });
//     if (!beforeUpdate)
//       return res.status(404).json({ message: "Kode tidak ada" });
//     console.log("Tipe Qty:", typeof qtyNumber, "Nilai Qty:", qtyNumber);
//     // Lakukan update
//     const wood = await Wood.findOneAndUpdate(
//       { code: code, stock: { $gte: qtyNumber } },
//       {
//         $inc: {
//           stock: -qtyNumber,
//           damagedStock: qtyNumber
//         },
//       },
//       { new: true, runValidators: true, strict: false } // Tambahkan runValidators
//     );

//     if (!wood) {
//       return res.status(400).json({
//         success: false,
//         message: "Stok tidak cukup",
//         currentStock: beforeUpdate.stock,
//       });
//     }

//     console.log(`✅ BERHASIL: Stock ${beforeUpdate.stock} -> ${wood.stock}`);
//     console.log(
//       `✅ BERHASIL: Damaged ${beforeUpdate.damagedStock} -> ${wood.damagedStock}`
//     );

//     return res.status(200).json({
//       success: true,
//       data: wood,
//     });
//   } catch (error) {
//     return res.status(500).json({ success: false, message: error.message });
//   }
// };

// export const woodDamage = async (req, res) => {
//   try {
//     const { code, qty, note } = req.body;
//     const qtyNumber = Number(qty);

//     const wood = await Wood.findOne({ code });
//     if (!wood || wood.stock < qtyNumber) {
//       return res.status(400).json({ message: "Stok tidak cukup" });
//     }

//     const stockBefore = wood.stock;
//     wood.stock -= qtyNumber;
//     await wood.save();

//     const trx = await WoodTransaction.create({
//       wood: wood._id,
//       code: wood.code,
//       type: "DAMAGE",
//       qty: qtyNumber,
//       stockBefore,
//       stockAfter: wood.stock,
//       note,
//       transactionCode: generateTransactionCode(),
//     });

//     res.status(200).json({
//       success: true,
//       message: "Kayu rusak dicatat",
//       data: trx,
//     });
//   } catch (error) {
//     res.status(500).json({ message: error.message });
//   }
// };

export const woodDamage = async (req, res) => {
  try {
    const code = String(req.body.code).trim();
    const qtyNumber = Number(req.body.qty);
    const note = req.body.note;

    if (!code || isNaN(qtyNumber) || qtyNumber <= 0) {
      return res.status(400).json({ success: false, message: "Input tidak valid" });
    }

    // Ambil data awal untuk stockBefore
    const before = await Wood.findOne({ code });
    if (!before) {
      return res.status(404).json({ success: false, message: "Kayu tidak ditemukan" });
    }

    // ✅ INI TEMPATNYA: update stock dan damagedStock
    const wood = await Wood.findOneAndUpdate(
      { code: code, stock: { $gte: qtyNumber } },
      {
        $inc: {
          stock: -qtyNumber,
          damagedStock: qtyNumber,
        },
      },
      { new: true, runValidators: true }
    );

    if (!wood) {
      return res.status(400).json({
        success: false,
        message: "Stok tidak cukup",
        currentStock: before.stock,
      });
    }

    // (opsional tapi disarankan) catat history transaksi
    const trx = await WoodTransaction.create({
      wood: wood._id,
      code: wood.code,
      type: "DAMAGE",
      qty: qtyNumber,
      stockBefore: before.stock,
      stockAfter: wood.stock,
      note,
      transactionCode: generateTransactionCode(),
    });

    return res.status(200).json({
      success: true,
      message: "Kayu rusak dicatat",
      data: wood,
      trx,
    });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
};