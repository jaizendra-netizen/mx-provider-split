require "spec"
require "../src/mx_provider_split"

describe MxProviderSplit do
  it "recognises providers from the MX host" do
    MxProviderSplit.provider("aspmx.l.google.com.").should eq "google"
    MxProviderSplit.provider("ALT1.ASPMX.L.GOOGLE.COM").should eq "google"
    MxProviderSplit.provider("acme-com.mail.protection.outlook.com").should eq "microsoft"
    MxProviderSplit.provider("mx1-us1.ppe-hosted.com").should eq "other"
    MxProviderSplit.provider("mxa-001.pphosted.com").should eq "gateway"
    MxProviderSplit.provider("").should eq "no mx"
  end

  it "does not match look-alike hosts" do
    MxProviderSplit.provider("google.com.evil.example").should eq "other"
    MxProviderSplit.provider("notgoogle.com").should eq "other"
  end

  it "splits a CSV" do
    g = MxProviderSplit.split("email,mx_host\na@x.com,aspmx.l.google.com\nb@y.com,\nc@z.com,mail.protection.outlook.com\n")
    g["google"].should eq ["a@x.com"]
    g["no mx"].should eq ["b@y.com"]
    g["microsoft"].should eq ["c@z.com"]
  end

  it "requires its columns" do
    expect_raises(ArgumentError, "missing column: mx_host") { MxProviderSplit.split("email\na@x.com\n") }
  end
end
