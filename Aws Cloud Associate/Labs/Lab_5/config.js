/*

# Application Configuration

Replace placeholders with real values.

<aws-region>
<cognito-domain-prefix>
<cognito-user-pool-id>
<cognito-app-client-id>
<cognito-identity-pool-id>
<cloudfront-domain>

====================================================
*/

const CONFIG = {};

CONFIG.AWS_REGION = "<aws-region>";

CONFIG.COGNITO_DOMAIN_STR = "<cognito-domain-prefix>";

CONFIG.COGNITO_USER_POOL_ID_STR = "<cognito-user-pool-id>";

CONFIG.COGNITO_USER_POOL_CLIENT_ID_STR = "<cognito-app-client-id>";

CONFIG.COGNITO_IDENTITY_POOL_ID_STR = "<cognito-identity-pool-id>";

CONFIG.CLOUDFRONT_DISTRO_STR = "<cloudfront-domain>";

CONFIG.BASE_NODE_SERVER_STR = "https://<cloudfront-domain>";

CONFIG.LOGIN_REDIRECT_URL = "https://<cloudfront-domain>/index.html";

CONFIG.LOGOUT_REDIRECT_URL = "https://<cloudfront-domain>/index.html";

CONFIG.RESPONSE_TYPE = "code";

CONFIG.SCOPES = [
"email",
"openid",
"phone",
"profile"
];

if (typeof module !== "undefined" && module.exports) {
module.exports = CONFIG;
}
