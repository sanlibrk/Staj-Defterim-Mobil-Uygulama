import java.io.InputStream;
import java.nio.file.Path;
import java.security.CodeSigner;
import java.security.MessageDigest;
import java.security.cert.X509Certificate;
import java.util.Enumeration;
import java.util.HexFormat;
import java.util.Locale;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;

/** Verify every app payload entry against the owner's expected upload certificate. */
class VerifySignedBundle {
    public static void main(String[] args) throws Exception {
        if (args.length != 2) throw new IllegalArgumentException("Expected bundle and certificate SHA-256");
        String expected = args[1].replace(":", "").toLowerCase(Locale.ROOT);
        if (!expected.matches("[0-9a-f]{64}")) throw new IllegalArgumentException("Invalid upload certificate SHA-256");
        byte[] buffer = new byte[64 * 1024];
        int verified = 0;
        boolean baseManifest = false;
        try (JarFile bundle = new JarFile(Path.of(args[0]).toFile(), true)) {
            Enumeration<JarEntry> entries = bundle.entries();
            while (entries.hasMoreElements()) {
                JarEntry entry = entries.nextElement();
                String name = entry.getName();
                if (entry.isDirectory() || name.toUpperCase(Locale.ROOT).matches("META-INF/[^/]+\\.(SF|RSA|DSA|EC)") ||
                    name.equalsIgnoreCase("META-INF/MANIFEST.MF")) continue;
                try (InputStream data = bundle.getInputStream(entry)) {
                    while (data.read(buffer) != -1) { /* JVM verifies each byte before signers are exposed. */ }
                }
                CodeSigner[] signers = entry.getCodeSigners();
                if (signers == null || signers.length != 1) {
                    throw new SecurityException("Expected a single upload signer for " + name);
                }
                X509Certificate leaf = (X509Certificate) signers[0].getSignerCertPath().getCertificates().getFirst();
                if (leaf.getSubjectX500Principal().getName().toLowerCase(Locale.ROOT).contains("cn=android debug")) {
                    throw new SecurityException("Android Debug signing cannot be used for a Play review bundle");
                }
                String fingerprint = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(leaf.getEncoded()));
                if (!expected.equals(fingerprint)) throw new SecurityException("Upload certificate mismatch");
                if (name.equals("base/manifest/AndroidManifest.xml")) baseManifest = true;
                verified++;
            }
        }
        if (verified == 0 || !baseManifest) throw new SecurityException("Missing AAB payload or manifest");
        System.out.printf("Verified %d AAB entries against the configured upload certificate.%n", verified);
    }
}
