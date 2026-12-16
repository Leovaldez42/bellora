const loadingPath = '/loading';
const welcomePath = '/welcome';
const founderPath = '/founder';
const whyPath = '/why';
const signUpPath = '/sign-up';
const emailCodePath = '/email-code';
const consentPath = '/consent';
const underagePath = '/under-18';
const applyPath = '/apply';
const homePath = '/home';
const chatsPath = '/chats';
const profilePath = '/profile';
const settingsPath = '/settings';
const aboutPath = '/about';

String? belloraRedirect({
  required bool ready,
  required bool hasError,
  required bool signedIn,
  required bool openApplication,
  required String location,
  required bool hasPendingEmail,
  required bool hasPendingMethod,
}) {
  if (!ready || hasError) {
    return location == loadingPath ? null : loadingPath;
  }
  if (location == loadingPath) {
    if (!signedIn) return welcomePath;
    return openApplication ? applyPath : homePath;
  }

  final public =
      location == welcomePath ||
      location == founderPath ||
      location == whyPath ||
      location == underagePath ||
      location.startsWith('/legal');
  final auth =
      location == signUpPath ||
      location == emailCodePath ||
      location == consentPath;

  if (!signedIn) {
    if (location == emailCodePath && !hasPendingEmail) return signUpPath;
    if (location == consentPath && !hasPendingMethod) return signUpPath;
    if (public || auth) return null;
    return welcomePath;
  }

  if (auth) return openApplication ? applyPath : homePath;
  return null;
}
