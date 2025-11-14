# Changelog

## v2.0 - Native n8n Nodes (Current)

### 🎉 Major Improvements

**No more `aws-sdk` dependency issues!**

This version uses native n8n nodes instead of custom Function nodes with aws-sdk, making it:

- ✅ **Compatible with n8n Cloud**
- ✅ **Easier to install** - no custom packages needed
- ✅ **More maintainable** - uses official n8n nodes
- ✅ **Better error handling** - native node error messages

### Changes

#### Replaced Nodes

1. **Textract Function → AWS Textract Node**
   - **Old**: Custom Function node using `require('aws-sdk')`
   - **New**: Native `n8n-nodes-base.awsTextract` node
   - **Benefit**: Built-in error handling, no package installation needed

2. **Bedrock LLM → OpenAI Parse Receipt**
   - **Old**: Custom Function node calling AWS Bedrock
   - **New**: Native `n8n-nodes-base.openAi` node with GPT-4
   - **Benefit**: More reliable, better JSON parsing, easier to configure

#### Updated Nodes

3. **Prepare Text for Parsing**
   - Updated to extract text from AWS Textract node's response format
   - Handles Textract's Blocks structure

4. **Validate Parsed Data**
   - Enhanced to parse OpenAI's response format
   - Better error handling for JSON extraction
   - Improved field validation

#### Credentials Required

**Before (v1.0):**

- Google Drive OAuth2
- Google Sheets OAuth2
- Slack API
- AWS credentials (via environment variables)

**Now (v2.0):**

- Google Drive OAuth2
- Google Sheets OAuth2  
- Slack API
- **AWS credentials** (via n8n credential manager)
- **OpenAI API key** (via n8n credential manager)

### Migration from v1.0

If you're upgrading from the old version:

1. **Import the new workflow.json**
2. **Add OpenAI credentials** in n8n (Credentials → New → OpenAI)
3. **Update AWS credentials** to use n8n's credential manager instead of env vars
4. **Remove** `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` environment variables
5. **Test** with a sample receipt

### Benefits

| Feature | v1.0 (Function nodes) | v2.0 (Native nodes) |
|---------|----------------------|---------------------|
| Works on n8n Cloud | ❌ No | ✅ Yes |
| Package installation required | ❌ Yes (aws-sdk) | ✅ No |
| Setup complexity | 🔴 High | 🟢 Low |
| Error messages | 🔴 Generic | 🟢 Detailed |
| Maintenance | 🔴 Manual | 🟢 Automatic |
| Credential management | 🟡 Environment vars | 🟢 n8n manager |

---

## v1.0 - Initial Release (Deprecated)

### Features

- Google Drive monitoring
- AWS Textract OCR via Function node
- AWS Bedrock LLM via Function node
- Google Sheets storage
- Slack notifications
- Parameterized Slack channel

### Issues

- ❌ Required `aws-sdk` npm package installation
- ❌ Didn't work on n8n Cloud
- ❌ Complex setup with environment variables
- ❌ Function nodes harder to debug

**This version is now deprecated. Please use v2.0.**
