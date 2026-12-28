/// Starts the id of every question the learner added by hand. The ids of a
/// pack can't contain a colon (docs/pack_format.md §12.5), so no pack ever
/// brings, changes or removes one of these.
const ownUidPrefix = 'own:';

/// Whether the learner added this question by hand.
bool isOwnUid(String uid) => uid.startsWith(ownUidPrefix);
