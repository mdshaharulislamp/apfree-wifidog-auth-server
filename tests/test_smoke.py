import os, sys, tempfile, unittest

tmp = tempfile.mkdtemp()
os.environ.update(PORTAL_DB=f"{tmp}/p.db", LOG_DB=f"{tmp}/l.db", TRACE_LOG=f"{tmp}/t.log",
                  ADMIN_PASS="test-password-123")
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import portal


class SmokeTest(unittest.TestCase):
    def test_voucher_login_and_access_control(self):
        portal.init_db()
        client = portal.app.test_client()
        self.assertEqual(client.get("/v1/login.html").status_code, 403)
        client.get("/v1/ping?gw_id=gw1")
        con = portal.sqlite3.connect(portal.DB)
        with con:
            con.execute("UPDATE access_points SET approved=1")
        code = portal.create_vouchers(con, 1, 60)[0]
        gw = dict(gw_address="192.168.1.1", gw_port="2060", gw_id="gw1",
                  mac="aa:bb:cc:dd:ee:ff", ip="192.168.1.10")
        phone = "01700000000"
        client.post("/v1/voucher.html",
                    data=dict(gw, action="check_voucher", code=code, phone=phone))
        otp = con.execute("SELECT code FROM otp_codes").fetchone()[0]
        reply = client.post("/v1/otp.html",
                            data=dict(gw, action="verify_otp", otp=otp, phone=phone))
        token = reply.location.split("token=")[1]
        self.assertEqual(client.get(f"/v1/auth?stage=login&token={token}").text, "Auth: 1\n")
        self.assertIn("/admin/login", client.get("/admin").location)
        con.close()


if __name__ == "__main__":
    unittest.main()
