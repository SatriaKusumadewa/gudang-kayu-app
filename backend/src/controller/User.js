import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import dotenv from "dotenv";
import { Admin } from "../models/User.js";

dotenv.config();

export const loginAdmin = async (req, res) => {
  const { username, password } = req.body;

  if (!username || !password) {
    return res
      .status(400)
      .json({ message: "Username dan password wajib diisi" });
  }

  try {
    const admin = await Admin.findOne({ username });
    if (!admin) {
      return res.status(404).json({ message: "Username tidak ditemukan" });
    }

    const isMatch = await bcrypt.compare(password, admin.password);
    if (!isMatch) {
      return res.status(401).json({ message: "Password salah" });
    }

    const payload = {
      id: admin._id,
      username: admin.username,
      email: admin.email,
      role: admin.role,
    };

    const token = jwt.sign(payload, process.env.SESION, {
      expiresIn: "2d", 
    });

    res.cookie("jwt", token, {
      httpOnly: true,
      sameSite: "strict",
      secure: process.env.NODE_ENV === "production",
      maxAge: 30 * 60 * 1000,
    });

    res.status(200).json({
      role: admin.role,
      token:token,
      message: "Login berhasil",
    });
  } catch (error) {
    console.error("Error saat login:", error);
    res.status(500).json({ message: "Terjadi kesalahan server", error });
  }
};

export const registerAdmin = async (req, res) => {
  const { username, password, role } = req.body;

  if (!username || !password || !role) {
    return res.status(400).json({ message: "Semua field wajib diisi" });
  }

  try {
    // Cek apakah username atau email sudah digunakan
    const existingUsername = await Admin.findOne({ username });

    if (existingUsername) {
      return res.status(400).json({ message: "Username sudah terdaftar" });
    }

    // Enkripsi password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Buat admin baru
    const admin = new Admin({
      username,
      password: hashedPassword,
      role,
    });

    await admin.save();
    res.status(201).json({ message: "Admin berhasil didaftarkan" });
  } catch (error) {
    console.error("Error saat register admin:", error);
    res.status(500).json({ message: "Terjadi kesalahan server" });
  }
};

// export const getAdminById = async (req, res) => {
//   try {
//     const admin = await Admin.findById(
//       req.params.id,
//       "username email role createdAt"
//     );
//     if (!admin) {
//       return res.status(404).json({ message: "Admin tidak ditemukan" });
//     }
//     res.status(200).json({ admin, message: "Data admin berhasil diambil" });
//   } catch (error) {
//     console.error("Gagal mengambil data admin:", error);
//     res.status(500).json({ message: "Gagal mengambil data admin", error });
//   }
// };

export const putPassword = async (req, res) => {
  try {
    const { oldPassword, newPassword } = req.body;

    if (!oldPassword || !newPassword) {
      return res
        .status(400)
        .json({ message: "Old password dan new password harus diisi" });
    }

    const token = req.cookies.jwt || req.headers.authorization?.split(" ")[1];
    if (!token) {
      return res.status(401).json({ message: "Tidak ada token" });
    }

    const decoded = jwt.verify(token, process.env.SESION || "secret");
    const adminId = decoded.id;

    const admin = await Admin.findById(adminId);
    if (!admin) {
      return res.status(404).json({ message: "Admin tidak ditemukan" });
    }

    const isOldPasswordCorrect = await bcrypt.compare(
      oldPassword,
      admin.password
    );
    if (!isOldPasswordCorrect) {
      return res.status(400).json({ message: "Password lama salah" });
    }

    const hashedNewPassword = await bcrypt.hash(newPassword, 10);

    admin.password = hashedNewPassword;
    await admin.save();

    res
      .status(200)
      .json({ message: "Password berhasil diubah", success: true });
  } catch (error) {
    console.error("Error ganti password:", error, error.message);
    res
      .status(500)
      .json({ message: "Terjadi kesalahan pada server", error: error.message });
      throw new Error(error.response?.data?.message || error.message);
  }
};

export const getProfile = async (req, res) => {
  const authHeader = req.headers.authorization;
  const token = authHeader && authHeader.split(" ")[1];

  if (!token) {
    return res.status(401).json({ message: "Unauthorized" });
  }

  try {
    const decoded = jwt.verify(token, process.env.SESION);
    const admin = await Admin.findById(decoded.id).select("-password");

    if (!admin) {
      return res.status(404).json({ message: "Admin tidak ditemukan" });
    }

    res.status(200).json({ message: "Profil berhasil diambil", data: admin });
  } catch (error) {
    console.error("Gagal verifikasi token:", error);
    res.status(500).json({ message: "Terjadi kesalahan server", error });
  }
};

export const getLogout = async (req, res) => {
  try {
    const token = req.cookies.jwt;

    if (!token) {
      return res
        .status(200)
        .json({ message: "Tidak ada token, sudah logout", success: true });
    }

    const decoded = jwt.verify(token, process.env.SESION || "secret");

    res.clearCookie("jwt", {
      httpOnly: true,
      sameSite: "strict",
      secure: process.env.NODE_ENV === "production",
      path: "/",
    });

    return res.status(200).json({ message: "Logout berhasil", success: true });
  } catch (error) {
    console.error("Logout error:", error);
    return res.status(500).json({ message: "Logout gagal", success: false });
  }
};


// ================= GET ALL USERS =================
export const getUsers = async (req, res) => {
  try {
    const users = await Admin.find().select("-password");
    res.status(200).json({ success: true, data: users });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// ================= GET USER BY ID =================
export const getUserById = async (req, res) => {
  try {
    const user = await Admin.findById(req.params.id).select("-password");
    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }
    res.status(200).json({ success: true, data: user });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// ================= UPDATE USER =================
export const updateUser = async (req, res) => {
  try {
    const { username, role } = req.body;

    const user = await Admin.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }

    if (username) user.username = username;
    if (role) user.role = role;

    await user.save();
    res.status(200).json({ success: true, message: "User berhasil diupdate" });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// ================= DELETE USER =================
export const deleteUser = async (req, res) => {
  try {
    const user = await Admin.findByIdAndDelete(req.params.id);
    if (!user) {
      return res.status(404).json({ message: "User tidak ditemukan" });
    }
    res.status(200).json({ success: true, message: "User berhasil dihapus" });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};