/**
 * Copyright (c) 2013, Andrew Fawcett
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without modification,
 *   are permitted provided that the following conditions are met:
 *
 * - Redistributions of source code must retain the above copyright notice,
 *      this list of conditions and the following disclaimer.
 * - Redistributions in binary form must reproduce the above copyright notice,
 *      this list of conditions and the following disclaimer in the documentation
 *      and/or other materials provided with the distribution.
 * - Neither the name of the Andrew Fawcett, nor the names of its contributors
 *      may be used to endorse or promote products derived from this software without
 *      specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
 *  ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 *  OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL
 *  THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 *  EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
 *  OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY
 *  OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 *  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 **/

/**
 * Various queries for the Lookup Rollup Summary custom object and cusotm metadata object
 **/
public class RollupSummariesSelector {
  @TestVisible
  private CustomObjectSelector m_customObjectSelector;

  @TestVisible
  private CustomMetadataSelector m_customMetadataSelector;

  // Cached rollups by configuration (see getCacheKey), each with its lookup index (see RollupIndex)
  private static Map<String, RollupIndex> rollupCacheByKey = new Map<String, RollupIndex>();

  // Cached Custom Object rollups by enforceSecurity. They are queried the same way for read and for edit,
  // so loading the forEdit rollups only needs to (re)load the Custom Metadata rollups
  private static Map<Boolean, List<RollupSummary>> customObjectRollupsBySecurity = new Map<Boolean, List<RollupSummary>>();

  /**
   * Custom Metadata getAll()/getInstance() truncate long text area fields to 255 characters.
   * A RelationshipCriteria2__c value of this length may be truncated,
   * if our selected record's field values are this length then reload records using forEdit to retrieve the full value
   **/
  @TestVisible
  private static final Integer LONG_TEXT_RELOAD_THRESHOLD = 255;

  private Boolean enforceSecurity;
  private Boolean forEdit;
  private RollupIndex index;

  /**
   * Rollups are statically cached, use this to clear the cache and force a fresh retrieval
   */
  public static void clearRollupCache() {
    rollupCacheByKey = new Map<String, RollupIndex>();
    customObjectRollupsBySecurity = new Map<Boolean, List<RollupSummary>>();
  }

  /**
   * used in test classes to pre-set rollup configurations because we can't stage/mock Custom Metadata types
   */
  @TestVisible
  private static void setRollupCache(
    Boolean enforceSecurity,
    Boolean forEdit,
    List<RollupSummary> rollups
  ) {
    rollupCacheByKey.put(
      getCacheKey(enforceSecurity, forEdit),
      new RollupIndex(rollups)
    );
    // the Custom Object rollups are cached on their own too, as they would be when loaded
    List<RollupSummary> customObjectRollups = new List<RollupSummary>();
    for (RollupSummary rollup : rollups) {
      if (rollup.Record instanceof LookupRollupSummary__c) {
        customObjectRollups.add(rollup);
      }
    }
    customObjectRollupsBySecurity.put(enforceSecurity, customObjectRollups);
  }

  public RollupSummariesSelector() {
    this(false, false);
  }

  public RollupSummariesSelector(boolean enforceSecurity) {
    this(enforceSecurity, false);
  }

  public RollupSummariesSelector(boolean enforceSecurity, boolean forEdit) {
    this.enforceSecurity = enforceSecurity == true;

    this.m_customObjectSelector = new CustomObjectSelector(
      this.enforceSecurity
    );

    // despite what the consumer requests,
    // prefer the fully complete CMDT (SOQL based) rollups if they are already cached
    this.forEdit =
      forEdit == true ||
      rollupCacheByKey.containsKey(getCacheKey(this.enforceSecurity, true));

    this.m_customMetadataSelector = new CustomMetadataSelector(
      this.enforceSecurity,
      this.forEdit
    );

    this.index = loadRollups();
  }

  /**
   * Returns the rollups for this selector's configuration (enforceSecurity and forEdit),
   * using cached data when available
   **/
  private RollupIndex loadRollups() {
    String cacheKey = getCacheKey(this.enforceSecurity, this.forEdit);
    RollupIndex cached = rollupCacheByKey.get(cacheKey);
    if (cached == null) {
      List<RollupSummary> customObjectRollups = customObjectRollupsBySecurity.get(
        this.enforceSecurity
      );
      if (customObjectRollups == null) {
        customObjectRollups = m_customObjectSelector.selectAll();
        customObjectRollupsBySecurity.put(
          this.enforceSecurity,
          customObjectRollups
        );
      }
      List<RollupSummary> summaries = new List<RollupSummary>(
        customObjectRollups
      );
      summaries.addAll(m_customMetadataSelector.selectAll());
      cached = new RollupIndex(summaries);
      rollupCacheByKey.put(cacheKey, cached);
    }
    return cached;
  }

  private static String getCacheKey(boolean enforceSecurity, boolean forEdit) {
    return (enforceSecurity
        ? 'withSecurityEnforced'
        : 'withoutSecurityEnforced') +
      '|' +
      (forEdit ? 'forEdit' : 'forRead');
  }

  /**
   * Returns all rollups for the given Id set (can contain either record Ids or DeveloperNames)
   **/
  public List<RollupSummary> selectById(Set<String> idSet) {
    Set<String> lowerCaseIds = toLowerCaseSet(idSet);
    List<RollupSummary> records = new List<RollupSummary>();
    for (RollupSummary rs : this.index.candidatesForIds(idSet, lowerCaseIds)) {
      // case ignore on the 18 but case match on the 15
      if (
        containsLowerCase(lowerCaseIds, rs.Id) ||
        idset.contains(rs.Id.left(15)) ||
        containsLowerCase(lowerCaseIds, rs.UniqueName)
      ) {
        records.add(rs);
      }
    }
    return ensureFullyLoaded(records);
  }

  /**
   * Returns active lookup rollup summary definitions for the given calculation mode and child objects
   **/
  public List<RollupSummary> selectActiveByChildObject(
    RollupSummaries.CalculationMode calculationMode,
    Set<String> childObjectNames
  ) {
    return selectActiveByChildObject(
      new List<RollupSummaries.CalculationMode>{ calculationMode },
      childObjectNames
    );
  }

  /**
   * Returns active lookup rollup summary definitions for the given calculation modes and child objects
   **/
  public List<RollupSummary> selectActiveByChildObject(
    List<RollupSummaries.CalculationMode> calculationModes,
    Set<String> childObjectNames
  ) {
    Set<String> lowerCaseModeNames = toLowerCaseModeNames(calculationModes);
    Set<String> lowerCaseChildObjectNames = toLowerCaseSet(childObjectNames);
    List<RollupSummary> records = new List<RollupSummary>();
    for (
      RollupSummary rs : this.index
        .candidatesForChildObjects(lowerCaseChildObjectNames)
    ) {
      if (
        rs.Active &&
        containsLowerCase(lowerCaseChildObjectNames, rs.ChildObject) &&
        containsLowerCase(lowerCaseModeNames, rs.CalculationMode)
      ) {
        records.add(rs);
      }
    }
    return ensureFullyLoaded(records);
  }

  /**
   * Returns active lookup rollup summary definitions for the given calculation modes and child or parent object
   **/
  public List<RollupSummary> selectActiveByParentObject(
    List<RollupSummaries.CalculationMode> calculationModes,
    Set<String> objectNames
  ) {
    Set<String> lowerCaseModeNames = toLowerCaseModeNames(calculationModes);
    Set<String> lowerCaseObjectNames = toLowerCaseSet(objectNames);
    List<RollupSummary> records = new List<RollupSummary>();
    for (
      RollupSummary rs : this.index
        .candidatesForParentObjects(lowerCaseObjectNames)
    ) {
      if (
        rs.Active &&
        containsLowerCase(lowerCaseObjectNames, rs.ParentObject) &&
        containsLowerCase(lowerCaseModeNames, rs.CalculationMode)
      ) {
        records.add(rs);
      }
    }
    return ensureFullyLoaded(records);
  }

  /**
   * Returns active lookup rollup summary definitions for the given rollup unique names
   **/
  public List<RollupSummary> selectActiveByUniqueName(Set<String> uniqueNames) {
    List<RollupSummary> records = new List<RollupSummary>();
    for (RollupSummary rs : selectByUniqueName(uniqueNames)) {
      if (rs.Active) {
        records.add(rs);
      }
    }
    return records;
  }

  /**
   * Returns active lookup rollup summary definitions for the given rollup unique names
   **/
  public List<RollupSummary> selectByUniqueName(Set<String> uniqueNames) {
    Set<String> lowerCaseUniqueNames = toLowerCaseSet(uniqueNames);
    List<RollupSummary> records = new List<RollupSummary>();
    for (
      RollupSummary rs : this.index
        .candidatesForUniqueNames(lowerCaseUniqueNames)
    ) {
      if (containsLowerCase(lowerCaseUniqueNames, rs.UniqueName)) {
        records.add(rs);
      }
    }
    return ensureFullyLoaded(records);
  }

  /**
   * When selecting a subset of rollups from Custom Metadata may have fields truncated to 255 characters.
   * If that happens we rebuild as forEdit and the requested Custom Metadata records are swapped
   * for their complete records
   **/
  private List<RollupSummary> ensureFullyLoaded(List<RollupSummary> summaries) {
    if (this.forEdit || !anyMayBeTruncated(summaries)) {
      return summaries;
    }

    // at least one filtered CMDT record maxed the retrieved field length
    // need to rebuild as "forEdit" so we can get the complete record
    this.forEdit = true;
    m_customMetadataSelector = new CustomMetadataSelector(
      this.enforceSecurity,
      true
    );
    // with the new forEdit and CMDT selector, rebuild the records and caches
    this.index = loadRollups();

    // swap for the "forEdit" records
    Map<String, RollupSummary> fullMetadataSummariesById = new Map<String, RollupSummary>();
    for (RollupSummary rs : this.index.summaries) {
      if (rs.Record instanceof LookupRollupSummary2__mdt && rs.Id != null) {
        fullMetadataSummariesById.put(rs.Id, rs);
      }
    }
    replaceMetadataSummaries(summaries, fullMetadataSummariesById);
    return summaries;
  }

  private static Boolean anyMayBeTruncated(List<RollupSummary> summaries) {
    for (RollupSummary rs : summaries) {
      if (rs.Record instanceof LookupRollupSummary2__mdt) {
        String criteria = ((LookupRollupSummary2__mdt) rs.Record)
          .RelationshipCriteria2__c;
        if (
          criteria != null &&
          criteria.length() >= LONG_TEXT_RELOAD_THRESHOLD
        ) {
          return true;
        }
      }
    }
    return false;
  }

  private static void replaceMetadataSummaries(
    List<RollupSummary> summaries,
    Map<String, RollupSummary> replacementsById
  ) {
    for (Integer i = 0; i < summaries.size(); i++) {
      RollupSummary summary = summaries[i];
      if (!(summary.Record instanceof LookupRollupSummary2__mdt)) {
        continue;
      }
      RollupSummary replacement = replacementsById.get(summary.Id);
      if (replacement != null) {
        summaries[i] = replacement;
      }
    }
  }

  /**
   * Returns lookup rollup summary definitions for all fields
   **/
  public List<RollupSummary> selectAll() {
    return this.index.summaries;
  }

  /**
   * Lowercases the given values once so they can be matched case-insensitively with containsLowerCase
   * (a Set lookup per check rather than a scan of the whole collection). A null collection yields an empty set.
   **/
  private static Set<String> toLowerCaseSet(Set<String> values) {
    Set<String> lowerCaseValues = new Set<String>();
    if (values != null) {
      for (String value : values) {
        lowerCaseValues.add(toLowerCaseOrNull(value));
      }
    }
    return lowerCaseValues;
  }

  private static Set<String> toLowerCaseModeNames(
    List<RollupSummaries.CalculationMode> calculationModes
  ) {
    Set<String> lowerCaseModeNames = new Set<String>();
    for (RollupSummaries.CalculationMode cm : calculationModes) {
      lowerCaseModeNames.add(cm.name().toLowerCase());
    }
    return lowerCaseModeNames;
  }

  /**
   * Case-insensitive membership check against a set built by toLowerCaseSet (null matches null)
   **/
  private static Boolean containsLowerCase(
    Set<String> lowerCaseValues,
    String val
  ) {
    return lowerCaseValues.contains(toLowerCaseOrNull(val));
  }

  private static String toLowerCaseOrNull(String val) {
    return val == null ? null : val.toLowerCase();
  }

  /**
   * Queries Custom Object store for rollups
   **/
  public class CustomObjectSelector extends fflib_SObjectSelector {
    public CustomObjectSelector(boolean enforceSecurity) {
      super(false, enforceSecurity, enforceSecurity);
    }

    public override List<Schema.SObjectField> getSObjectFieldList() {
      return new List<Schema.SObjectField>{
        LookupRollupSummary__c.Name,
        LookupRollupSummary__c.Active__c,
        LookupRollupSummary__c.AggregateOperation__c,
        LookupRollupSummary__c.AggregateResultField__c,
        LookupRollupSummary__c.CalculationMode__c,
        LookupRollupSummary__c.ChildObject__c,
        LookupRollupSummary__c.ConcatenateDelimiter__c,
        LookupRollupSummary__c.FieldToAggregate__c,
        LookupRollupSummary__c.FieldToOrderBy__c,
        LookupRollupSummary__c.ParentObject__c,
        LookupRollupSummary__c.RelationshipCriteria__c,
        LookupRollupSummary__c.RelationshipCriteriaFields__c,
        LookupRollupSummary__c.RelationshipField__c,
        LookupRollupSummary__c.UniqueName__c,
        LookupRollupSummary__c.CalculationSharingMode__c,
        LookupRollupSummary__c.TestCode__c,
        LookupRollupSummary__c.TestCodeSeeAllData__c,
        LookupRollupSummary__c.AggregateAllRows__c,
        LookupRollupSummary__c.RowLimit__c
      };
    }

    public override Schema.SObjectType getSObjectType() {
      return LookupRollupSummary__c.sObjectType;
    }

    /**
     * Select all
     **/
    public List<RollupSummary> selectAll() {
      return RollupSummary.toList(Database.query(newQueryFactory().toSOQL()));
    }
  }

  /**
   * Queries Custom Metadata store for rollups
   **/
  public virtual class CustomMetadataSelector extends fflib_SObjectSelector {
    private boolean forEdit = false;

    public CustomMetadataSelector(boolean enforceSecurity) {
      this(enforceSecurity, false);
    }

    public CustomMetadataSelector(boolean enforceSecurity, boolean forEdit) {
      super(false, enforceSecurity, enforceSecurity);
      this.forEdit = forEdit;
    }

    public override List<Schema.SObjectField> getSObjectFieldList() {
      List<Schema.SObjectField> selectorFields = new List<Schema.SObjectField>{
        LookupRollupSummary2__mdt.Id,
        LookupRollupSummary2__mdt.Label,
        LookupRollupSummary2__mdt.DeveloperName,
        LookupRollupSummary2__mdt.Active__c,
        LookupRollupSummary2__mdt.AggregateOperation__c,
        LookupRollupSummary2__mdt.AggregateResultField__c,
        LookupRollupSummary2__mdt.BypassPermissionApiName__c,
        LookupRollupSummary2__mdt.CalculationMode__c,
        LookupRollupSummary2__mdt.ChildObject__c,
        LookupRollupSummary2__mdt.ConcatenateDelimiter__c,
        LookupRollupSummary2__mdt.FieldToAggregate__c,
        LookupRollupSummary2__mdt.FieldToOrderBy__c,
        LookupRollupSummary2__mdt.ParentObject__c,
        LookupRollupSummary2__mdt.RelationshipCriteria__c,
        LookupRollupSummary2__mdt.RelationshipCriteria2__c,
        LookupRollupSummary2__mdt.RelationshipCriteriaFields__c,
        LookupRollupSummary2__mdt.RelationshipField__c,
        LookupRollupSummary2__mdt.CalculationSharingMode__c,
        LookupRollupSummary2__mdt.TestCode__c,
        LookupRollupSummary2__mdt.TestCodeSeeAllData__c,
        LookupRollupSummary2__mdt.Description__c,
        LookupRollupSummary2__mdt.AggregateAllRows__c,
        LookupRollupSummary2__mdt.RowLimit__c
      };
      if (forEdit) {
        selectorFields.add(LookupRollupSummary2__mdt.TestCode2__c);
        selectorFields.add(LookupRollupSummary2__mdt.TestCodeParent__c);
      }

      return selectorFields;
    }

    public override Schema.SObjectType getSObjectType() {
      return LookupRollupSummary2__mdt.sObjectType;
    }

    public List<RollupSummary> selectById(Set<String> idSet) {
      if (this.forEdit) {
        return RollupSummary.toList(
          this.queryLookupRollupSummaries(
            newQueryFactory().setCondition('Id IN :ids').toSOQL(),
            new Map<String, Object>{ 'ids' => idSet }
          ),
          true // records from SOQL are writable
        );
      } else {
        List<SObject> records = new List<SObject>();
        for (String idVal : idSet) {
          SObject record = this.getLookupRollupSummaryByDeveloperNameOrId(
            idVal
          );
          if (record != null) {
            records.add(record);
          }
        }

        return RollupSummary.toList(records);
      }
    }

    public List<RollupSummary> selectByDeveloperName(String developerName) {
      if (this.forEdit) {
        return RollupSummary.toList(
          this.queryLookupRollupSummaries(
            newQueryFactory()
              .setCondition('DeveloperName = :developerName')
              .toSOQL(),
            new Map<String, Object>{ 'developerName' => developerName }
          ),
          true // records from SOQL are writable
        );
      } else {
        List<SObject> records = new List<SObject>();
        SObject record = this.getLookupRollupSummaryByDeveloperNameOrId(
          developerName
        );
        if (record != null) {
          records.add(record);
        }
        return RollupSummary.toList(records);
      }
    }

    /**
     * Select all
     **/
    public List<RollupSummary> selectAll() {
      if (this.forEdit) {
        return RollupSummary.toList(
          this.queryLookupRollupSummaries(
            newQueryFactory()
              .addOrdering(
                LookupRollupSummary2__mdt.Label,
                fflib_QueryFactory.SortOrder.ASCENDING
              )
              .toSOQL(),
            new Map<String, Object>()
          ),
          true // records from SOQL are writable
        );
      } else {
        return RollupSummary.toList(this.getLookupRollupSummaries());
      }
    }

    protected virtual List<SObject> queryLookupRollupSummaries(
      String query,
      Map<String, Object> bindVariables
    ) {
      return Database.queryWithBinds(
        query,
        bindVariables,
        AccessLevel.SYSTEM_MODE
      );
    }

    protected virtual List<SObject> getLookupRollupSummaries() {
      return LookupRollupSummary2__mdt.getAll().values();
    }

    protected virtual SObject getLookupRollupSummaryByDeveloperNameOrId(
      String developerNameOrId
    ) {
      return LookupRollupSummary2__mdt.getInstance(developerNameOrId);
    }
  }

  /**
   * Holds a selector's rollups and narrows down the rollups a select has to examine, so a select costs in
   * proportion to the rollups that can match rather than to every rollup in the org. Each map holds the rollups
   * with a given (lower case) key and is built lazily, in one pass, the first time a select needs it.
   *
   * Selects still apply their full criteria to every candidate, so results contain the same rollups as scanning
   * the whole list, including after a caller changes Active or CalculationMode on a cached rollup. The indexed
   * keys (Id, unique name, child and parent object) are not expected to change on cached rollups. Results are
   * not sorted: no caller depends on their order. Rollups without an Id (unsaved records) are never selected by Id.
   **/
  private class RollupIndex {
    private final List<RollupSummary> summaries;
    // the size the maps were built for: if rollups are added to the list, the maps are rebuilt
    private Integer indexedSize;
    private Map<String, List<RollupSummary>> byChildObject;
    private Map<String, List<RollupSummary>> byParentObject;
    private Map<String, List<RollupSummary>> byUniqueName;
    // lower case Id
    private Map<String, List<RollupSummary>> byId;
    // case sensitive 15 character Id
    private Map<String, List<RollupSummary>> byShortId;

    private RollupIndex(List<RollupSummary> summaries) {
      this.summaries = summaries;
    }

    private List<RollupSummary> candidatesForChildObjects(
      Set<String> lowerCaseNames
    ) {
      resetIfListChanged();
      if (byChildObject == null) {
        byChildObject = new Map<String, List<RollupSummary>>();
        for (RollupSummary rs : summaries) {
          add(byChildObject, toLowerCaseOrNull(rs.ChildObject), rs);
        }
      }
      return addAll(new List<RollupSummary>(), byChildObject, lowerCaseNames);
    }

    private List<RollupSummary> candidatesForParentObjects(
      Set<String> lowerCaseNames
    ) {
      resetIfListChanged();
      if (byParentObject == null) {
        byParentObject = new Map<String, List<RollupSummary>>();
        for (RollupSummary rs : summaries) {
          add(byParentObject, toLowerCaseOrNull(rs.ParentObject), rs);
        }
      }
      return addAll(new List<RollupSummary>(), byParentObject, lowerCaseNames);
    }

    private List<RollupSummary> candidatesForUniqueNames(
      Set<String> lowerCaseNames
    ) {
      resetIfListChanged();
      return addAll(
        new List<RollupSummary>(),
        getByUniqueName(),
        lowerCaseNames
      );
    }

    /**
     * A rollup can match on its Id, its 15 character Id and its unique name, so it is only returned once
     **/
    private List<RollupSummary> candidatesForIds(
      Set<String> ids,
      Set<String> lowerCaseIds
    ) {
      resetIfListChanged();
      if (byId == null) {
        byId = new Map<String, List<RollupSummary>>();
        byShortId = new Map<String, List<RollupSummary>>();
        for (RollupSummary rs : summaries) {
          String id = rs.Id;
          if (id != null) {
            add(byId, id.toLowerCase(), rs);
            add(byShortId, id.left(15), rs);
          }
        }
      }
      List<RollupSummary> candidates = new List<RollupSummary>();
      addAll(candidates, byId, lowerCaseIds);
      addAll(candidates, byShortId, ids);
      addAll(candidates, getByUniqueName(), lowerCaseIds);
      return candidates.size() > 1
        ? new List<RollupSummary>(new Set<RollupSummary>(candidates))
        : candidates;
    }

    private Map<String, List<RollupSummary>> getByUniqueName() {
      if (byUniqueName == null) {
        byUniqueName = new Map<String, List<RollupSummary>>();
        for (RollupSummary rs : summaries) {
          add(byUniqueName, toLowerCaseOrNull(rs.UniqueName), rs);
        }
      }
      return byUniqueName;
    }

    private void resetIfListChanged() {
      if (indexedSize != summaries.size()) {
        indexedSize = summaries.size();
        byChildObject = null;
        byParentObject = null;
        byUniqueName = null;
        byId = null;
        byShortId = null;
      }
    }

    private void add(
      Map<String, List<RollupSummary>> rollupsByKey,
      String key,
      RollupSummary rollup
    ) {
      List<RollupSummary> rollups = rollupsByKey.get(key);
      if (rollups == null) {
        rollups = new List<RollupSummary>();
        rollupsByKey.put(key, rollups);
      }
      rollups.add(rollup);
    }

    private List<RollupSummary> addAll(
      List<RollupSummary> candidates,
      Map<String, List<RollupSummary>> rollupsByKey,
      Set<String> keys
    ) {
      for (String key : keys) {
        List<RollupSummary> rollups = rollupsByKey.get(key);
        if (rollups != null) {
          candidates.addAll(rollups);
        }
      }
      return candidates;
    }
  }
}
