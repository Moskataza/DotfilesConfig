import fs from 'node:fs';
import path from 'node:path';

function renameOrCopyToSibling(stageDir, parentDir) {
  const sibling = path.join(
    parentDir,
    `.pstack.swap.${process.pid}.${Date.now()}.${Math.random().toString(16).slice(2, 8)}`,
  );
  try {
    fs.renameSync(stageDir, sibling);
    return sibling;
  } catch (err) {
    if (err.code !== 'EXDEV') throw err;
    fs.cpSync(stageDir, sibling, { recursive: true, force: true });
    fs.rmSync(stageDir, { recursive: true, force: true });
    return sibling;
  }
}

export function atomicSwapPlugin(stageDir, targetPluginDir) {
  const parentDir = path.dirname(targetPluginDir);
  const prevDir = `${targetPluginDir}.prev`;
  fs.mkdirSync(parentDir, { recursive: true });

  const localStageDir =
    path.dirname(path.resolve(stageDir)) === path.resolve(parentDir)
      ? stageDir
      : renameOrCopyToSibling(stageDir, parentDir);

  let movedCurrentToPrev = false;

  try {
    if (fs.existsSync(targetPluginDir)) {
      fs.rmSync(prevDir, { recursive: true, force: true });
      fs.renameSync(targetPluginDir, prevDir);
      movedCurrentToPrev = true;
    }

    fs.renameSync(localStageDir, targetPluginDir);
    return {
      targetPluginDir,
      prevDir: movedCurrentToPrev ? prevDir : null,
    };
  } catch (err) {
    if (movedCurrentToPrev && fs.existsSync(prevDir) && !fs.existsSync(targetPluginDir)) {
      try {
        fs.renameSync(prevDir, targetPluginDir);
      } catch {
        // Best-effort restore on failed swap.
      }
    }
    fs.rmSync(localStageDir, { recursive: true, force: true });
    throw err;
  }
}

export function ensureModelSheet(targetProfileDir, overlayModelSheetPath) {
  const sheetPath = path.join(targetProfileDir, '.agents', 'pstack-models.md');
  if (fs.existsSync(sheetPath)) {
    return { path: sheetPath, created: false };
  }
  fs.mkdirSync(path.dirname(sheetPath), { recursive: true });
  fs.copyFileSync(overlayModelSheetPath, sheetPath);
  return { path: sheetPath, created: true };
}

export function rollbackPlugin(targetPluginDir) {
  const prevDir = `${targetPluginDir}.prev`;
  if (!fs.existsSync(prevDir)) {
    throw new Error(`No rollback backup found at ${prevDir}`);
  }

  const tempCurrent = `${targetPluginDir}.rollback-tmp.${process.pid}.${Date.now()}`;
  let movedCurrent = false;

  try {
    if (fs.existsSync(targetPluginDir)) {
      fs.renameSync(targetPluginDir, tempCurrent);
      movedCurrent = true;
    }
    fs.renameSync(prevDir, targetPluginDir);
    if (movedCurrent) {
      fs.rmSync(tempCurrent, { recursive: true, force: true });
    }
    return { targetPluginDir, restoredFrom: prevDir };
  } catch (err) {
    if (movedCurrent && fs.existsSync(tempCurrent) && !fs.existsSync(targetPluginDir)) {
      try {
        fs.renameSync(tempCurrent, targetPluginDir);
      } catch {
        // Best-effort restore.
      }
    }
    throw err;
  }
}
