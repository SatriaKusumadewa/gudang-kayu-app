import express from "express";
import cors from "cors";
import bodyParser from "body-parser";
import cookieParser from "cookie-parser";
import dotenv from "dotenv";
import connectDB from "./config/db.js";
import routeAdmin from "./routes/User.js";
import routeWood from "./routes/wood.js";

dotenv.config();

const app = express();
const PORT = process.env.PORT;
const URL = process.env.MONGO_URL;

connectDB();

app.use(express.json());
app.use(cookieParser());
app.use(cors());

app.use("/user", routeAdmin);
app.use("/kayu", routeWood);


app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});

// app.listen(4000, "0.0.0.0", () => {
//   console.log(`Server is running on port ${PORT}`);
// });