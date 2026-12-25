from werkzeug.security import check_password_hash, generate_password_hash


hashed = "scrypt:32768:8:1$uA0cu10BulaHyhZD$87ef97f8800734cb2aa9a64da554920350c62e74108ced10de71183ff1dc8df8796959a0cd62de769f548ccbb0986aab5d6e3b870c71fb9287fbbee6cc21838d"
password = "test123"

# Test checking the hash
is_match = check_password_hash(hashed, password)
print(f"Password matches hash: {is_match}")