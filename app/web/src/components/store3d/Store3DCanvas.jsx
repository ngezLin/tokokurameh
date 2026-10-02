import React, { useEffect, useRef } from "react";
import * as THREE from "three";
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js";
import {
  getCementSackTexture,
  getMortarTexture,
  getPaintCanTexture,
  getMainStoreSignTexture,
  getZoneSignTexture,
  getTruckDoorTexture,
  getWarehouseFloorTexture,
  getCashierScreenTexture,
} from "./textureGenerators";
import { soundFX } from "./audioEffects";

export default function Store3DCanvas({
  selectedZone,
  isNight,
  simSpeed = 1,
  onSelectItem,
  onHoverItem,
  onUpdateBubbles,
  className = "",
}) {
  const mountRef = useRef(null);

  // References to communicate between React props and the Three.js animation loop
  const stateRef = useRef({
    selectedZone,
    isNight,
    simSpeed,
    targetCameraPos: null,
    targetLookAt: null,
    hoveredMesh: null,
    activeItem: null,
  });

  // Keep stateRef up to date with props
  useEffect(() => {
    stateRef.current.isNight = isNight;
    stateRef.current.simSpeed = simSpeed;
  }, [isNight, simSpeed]);

  // Handle camera view changes from React UI
  useEffect(() => {
    if (selectedZone && stateRef.current.cameraMoveFunc) {
      stateRef.current.cameraMoveFunc(selectedZone);
    }
  }, [selectedZone]);

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    // 1. Scene & Setup
    const scene = new THREE.Scene();
    scene.background = new THREE.Color(isNight ? 0x090d16 : 0xebf4ff);
    scene.fog = new THREE.FogExp2(isNight ? 0x090d16 : 0xebf4ff, 0.015);

    const width = container.clientWidth || window.innerWidth;
    const height = container.clientHeight || window.innerHeight;

    const camera = new THREE.PerspectiveCamera(45, width / height, 0.1, 200);
    camera.position.set(18, 16, 20);

    const renderer = new THREE.WebGLRenderer({
      antialias: true,
      powerPreference: "high-performance",
    });
    renderer.setSize(width, height);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = isNight ? 0.9 : 1.1;

    container.innerHTML = "";
    container.appendChild(renderer.domElement);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true;
    controls.dampingFactor = 0.05;
    controls.maxPolarAngle = Math.PI / 2 - 0.04; // Don't go below ground
    controls.minDistance = 3;
    controls.maxDistance = 50;
    controls.target.set(0, 1.5, 0);

    // Clickable interactive product meshes map
    const interactiveMeshes = [];

    // 2. Lighting System
    const ambientLight = new THREE.AmbientLight(
      isNight ? 0x334155 : 0xffffff,
      isNight ? 0.6 : 0.85
    );
    scene.add(ambientLight);

    const sunLight = new THREE.DirectionalLight(
      isNight ? 0x60a5fa : 0xfffaed,
      isNight ? 0.3 : 1.4
    );
    sunLight.position.set(20, 25, 15);
    sunLight.castShadow = true;
    sunLight.shadow.mapSize.width = 2048;
    sunLight.shadow.mapSize.height = 2048;
    sunLight.shadow.camera.near = 0.5;
    sunLight.shadow.camera.far = 80;
    const d = 25;
    sunLight.shadow.camera.left = -d;
    sunLight.shadow.camera.right = d;
    sunLight.shadow.camera.top = d;
    sunLight.shadow.camera.bottom = -d;
    sunLight.shadow.bias = -0.0005;
    scene.add(sunLight);

    // Warehouse Interior High-bay Lamps (glowing warm spotlights)
    const lampPositions = [
      [-5, 7, 3], // Semen aisle
      [5, 7, 3],  // Cat aisle
      [-5, 7, -3], // Besi aisle
      [5, 7, -3],  // Bata aisle
      [0, 6, 5],   // Cashier
      [-10, 6, 6], // Truck loading bay
    ];

    const interiorLights = [];
    lampPositions.forEach(([x, y, z]) => {
      // Lamp fixture fixture
      const fixtureGeo = new THREE.CylinderGeometry(0.3, 0.45, 0.25, 16);
      const fixtureMat = new THREE.MeshStandardMaterial({
        color: 0x1e293b,
        roughness: 0.4,
      });
      const fixture = new THREE.Mesh(fixtureGeo, fixtureMat);
      fixture.position.set(x, y, z);
      scene.add(fixture);

      // Glowing light bulb
      const bulbGeo = new THREE.SphereGeometry(0.18, 16, 16);
      const bulbMat = new THREE.MeshBasicMaterial({
        color: isNight ? 0xfef08a : 0xffffff,
      });
      const bulb = new THREE.Mesh(bulbGeo, bulbMat);
      bulb.position.set(x, y - 0.1, z);
      scene.add(bulb);

      // Downward point light
      const pointLight = new THREE.PointLight(
        0xfef08a,
        isNight ? 2.5 : 1.2,
        15,
        1.5
      );
      pointLight.position.set(x, y - 0.2, z);
      pointLight.castShadow = !isNight;
      scene.add(pointLight);
      interiorLights.push({ pointLight, bulbMat });
    });

    // 3. Ground & Warehouse Floor
    // Outer grass / landscape
    const groundGeo = new THREE.PlaneGeometry(80, 80);
    const groundMat = new THREE.MeshStandardMaterial({
      color: isNight ? 0x0f172a : 0xdcfce7,
      roughness: 0.9,
    });
    const ground = new THREE.Mesh(groundGeo, groundMat);
    ground.rotation.x = -Math.PI / 2;
    ground.position.y = -0.05;
    ground.receiveShadow = true;
    scene.add(ground);

    // Front asphalt road / driveway
    const roadGeo = new THREE.PlaneGeometry(70, 16);
    const roadMat = new THREE.MeshStandardMaterial({
      color: 0x334155,
      roughness: 0.8,
    });
    const road = new THREE.Mesh(roadGeo, roadMat);
    road.rotation.x = -Math.PI / 2;
    road.position.set(0, -0.03, 18);
    road.receiveShadow = true;
    scene.add(road);

    // Road dashed line
    const dashLineGeo = new THREE.PlaneGeometry(60, 0.4);
    const dashLineMat = new THREE.MeshBasicMaterial({ color: 0xfacc15 });
    const dashLine = new THREE.Mesh(dashLineGeo, dashLineMat);
    dashLine.rotation.x = -Math.PI / 2;
    dashLine.position.set(0, -0.02, 18);
    scene.add(dashLine);

    // Warehouse polished concrete floor
    const warehouseFloorGeo = new THREE.PlaneGeometry(26, 22);
    const warehouseFloorMat = new THREE.MeshStandardMaterial({
      map: getWarehouseFloorTexture(),
      roughness: 0.35,
      metalness: 0.05,
    });
    const warehouseFloor = new THREE.Mesh(warehouseFloorGeo, warehouseFloorMat);
    warehouseFloor.rotation.x = -Math.PI / 2;
    warehouseFloor.position.set(0, 0, 0);
    warehouseFloor.receiveShadow = true;
    scene.add(warehouseFloor);

    // Yellow warehouse safety walkway borders
    const safetyBorderMat = new THREE.MeshBasicMaterial({ color: 0xfacc15 });
    const safetyBorder1 = new THREE.Mesh(
      new THREE.PlaneGeometry(0.25, 22),
      safetyBorderMat
    );
    safetyBorder1.rotation.x = -Math.PI / 2;
    safetyBorder1.position.set(-1.8, 0.005, 0);
    scene.add(safetyBorder1);

    const safetyBorder2 = new THREE.Mesh(
      new THREE.PlaneGeometry(0.25, 22),
      safetyBorderMat
    );
    safetyBorder2.rotation.x = -Math.PI / 2;
    safetyBorder2.position.set(1.8, 0.005, 0);
    scene.add(safetyBorder2);

    // Zebra pedestrian crossing leading into the main store aisle
    for (let i = -1.2; i <= 1.2; i += 0.6) {
      const zebra = new THREE.Mesh(
        new THREE.PlaneGeometry(0.35, 1.8),
        new THREE.MeshBasicMaterial({ color: 0xffffff })
      );
      zebra.rotation.x = -Math.PI / 2;
      zebra.position.set(i, 0.006, 9.8);
      scene.add(zebra);
    }

    // 4. Warehouse Architecture (Columns, Trusses, Walls, Signs)
    const columnMat = new THREE.MeshStandardMaterial({
      color: 0xf59e0b, // Industrial yellow steel
      metalness: 0.6,
      roughness: 0.3,
    });
    const columnGeo = new THREE.BoxGeometry(0.5, 7.5, 0.5);

    const columnCoords = [
      [-12, 3.75, 10],
      [12, 3.75, 10],
      [-12, 3.75, 0],
      [12, 3.75, 0],
      [-12, 3.75, -10],
      [12, 3.75, -10],
      [-2, 3.75, 10],
      [2, 3.75, 10],
    ];

    columnCoords.forEach(([x, y, z]) => {
      const col = new THREE.Mesh(columnGeo, columnMat);
      col.position.set(x, y, z);
      col.castShadow = true;
      col.receiveShadow = true;
      scene.add(col);
    });

    // Roof Truss Girders (Steel beams overhead)
    const trussMat = new THREE.MeshStandardMaterial({
      color: 0x475569,
      metalness: 0.7,
      roughness: 0.4,
    });
    [-10, 0, 10].forEach((zPos) => {
      const beam = new THREE.Mesh(
        new THREE.BoxGeometry(24.5, 0.4, 0.4),
        trussMat
      );
      beam.position.set(0, 7.4, zPos);
      scene.add(beam);
    });

    // Longitudinal beams
    [-12, 12, 0].forEach((xPos) => {
      const beam = new THREE.Mesh(
        new THREE.BoxGeometry(0.4, 0.4, 20),
        trussMat
      );
      beam.position.set(xPos, 7.4, 0);
      scene.add(beam);
    });

    // Back warehouse corrugated wall
    const wallMat = new THREE.MeshStandardMaterial({
      color: 0x94a3b8,
      roughness: 0.7,
      metalness: 0.2,
    });
    const backWall = new THREE.Mesh(new THREE.BoxGeometry(25, 7, 0.4), wallMat);
    backWall.position.set(0, 3.5, -10.2);
    backWall.receiveShadow = true;
    scene.add(backWall);

    // Left and right side half-walls
    const leftWall = new THREE.Mesh(new THREE.BoxGeometry(0.4, 7, 20), wallMat);
    leftWall.position.set(-12.2, 3.5, 0);
    scene.add(leftWall);

    const rightWall = new THREE.Mesh(new THREE.BoxGeometry(0.4, 7, 20), wallMat);
    rightWall.position.set(12.2, 3.5, 0);
    scene.add(rightWall);

    // Main Store Signboard Billboard at Storefront
    const signGeo = new THREE.BoxGeometry(14, 3.2, 0.3);
    const signMat = new THREE.MeshStandardMaterial({
      map: getMainStoreSignTexture(),
      roughness: 0.3,
    });
    const mainSign = new THREE.Mesh(signGeo, signMat);
    mainSign.position.set(0, 8.8, 10);
    mainSign.castShadow = true;
    scene.add(mainSign);

    // 5. Zone Hanging Signs
    function createZoneSign(title, sub, x, z) {
      const geo = new THREE.BoxGeometry(3.6, 1.1, 0.1);
      const mat = new THREE.MeshStandardMaterial({
        map: getZoneSignTexture(title, sub),
        roughness: 0.4,
      });
      const mesh = new THREE.Mesh(geo, mat);
      mesh.position.set(x, 5.8, z);
      scene.add(mesh);

      // Hanging cables
      const cableMat = new THREE.MeshBasicMaterial({ color: 0x94a3b8 });
      const c1 = new THREE.Mesh(new THREE.CylinderGeometry(0.015, 0.015, 1.6), cableMat);
      c1.position.set(x - 1.4, 6.6, z);
      const c2 = new THREE.Mesh(new THREE.CylinderGeometry(0.015, 0.015, 1.6), cableMat);
      c2.position.set(x + 1.4, 6.6, z);
      scene.add(c1);
      scene.add(c2);
    }

    createZoneSign("SEMEN & MORTAR", "SEMEN GRESIK & MU", -5.5, 3.5);
    createZoneSign("CAT & FINISHING", "DULUX • NO DROP", 5.5, 3.5);
    createZoneSign("BESI BETON & BAJA", "BESI ULIR & SPANDEK", -6, -3.5);
    createZoneSign("BATA & PASIR", "HEBEL • PASIR LUMAJANG", 6, -3.5);

    // 6. Helper: Wooden Pallet Generator
    function createPallet(x, y, z) {
      const palletGroup = new THREE.Group();
      const woodMat = new THREE.MeshStandardMaterial({
        color: 0xb45309,
        roughness: 0.8,
      });

      // Bottom runners
      for (let i = -0.9; i <= 0.9; i += 0.9) {
        const runner = new THREE.Mesh(new THREE.BoxGeometry(2.2, 0.12, 0.15), woodMat);
        runner.position.set(0, 0.06, i);
        runner.castShadow = true;
        runner.receiveShadow = true;
        palletGroup.add(runner);
      }

      // Top deck boards
      for (let i = -1.0; i <= 1.0; i += 0.35) {
        const board = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.06, 2.2), woodMat);
        board.position.set(i, 0.15, 0);
        board.castShadow = true;
        board.receiveShadow = true;
        palletGroup.add(board);
      }

      palletGroup.position.set(x, y, z);
      scene.add(palletGroup);
      return palletGroup;
    }

    // 7. Zone: Semen & Mortar (Cement bags stacked on pallets)
    createPallet(-5.5, 0, 2);
    createPallet(-5.5, 0, 4.5);

    // Stacked Semen Gresik bags
    const cementGeo = new THREE.BoxGeometry(0.85, 0.26, 0.55);
    const cementTexture = getCementSackTexture();
    const cementMat = new THREE.MeshStandardMaterial({
      map: cementTexture,
      roughness: 0.7,
    });

    const cementMeshGroup = new THREE.Group();
    // Build neat realistic pallet stack
    for (let layer = 0; layer < 4; layer++) {
      const y = 0.3 + layer * 0.28;
      const isAlt = layer % 2 === 1;

      if (!isAlt) {
        for (let row = -0.6; row <= 0.6; row += 0.6) {
          const bag = new THREE.Mesh(cementGeo, cementMat);
          bag.position.set(row, y, 0);
          bag.rotation.y = (Math.random() - 0.5) * 0.05;
          bag.castShadow = true;
          bag.receiveShadow = true;
          cementMeshGroup.add(bag);
        }
      } else {
        for (let col = -0.6; col <= 0.6; col += 0.6) {
          const bag = new THREE.Mesh(cementGeo, cementMat);
          bag.position.set(0, y, col);
          bag.rotation.y = Math.PI / 2 + (Math.random() - 0.5) * 0.05;
          bag.castShadow = true;
          bag.receiveShadow = true;
          cementMeshGroup.add(bag);
        }
      }
    }
    cementMeshGroup.position.set(-5.5, 0, 2);
    cementMeshGroup.userData = { productId: "semen-gresik" };
    scene.add(cementMeshGroup);
    interactiveMeshes.push(cementMeshGroup);

    // Mortar MU-380 Stack
    const mortarGeo = new THREE.BoxGeometry(0.85, 0.26, 0.55);
    const mortarTexture = getMortarTexture();
    const mortarMat = new THREE.MeshStandardMaterial({
      map: mortarTexture,
      roughness: 0.7,
    });

    const mortarMeshGroup = new THREE.Group();
    for (let layer = 0; layer < 4; layer++) {
      const y = 0.3 + layer * 0.28;
      for (let row = -0.55; row <= 0.55; row += 0.55) {
        const bag = new THREE.Mesh(mortarGeo, mortarMat);
        bag.position.set(row, y, 0);
        bag.castShadow = true;
        bag.receiveShadow = true;
        mortarMeshGroup.add(bag);
      }
    }
    mortarMeshGroup.position.set(-5.5, 0, 4.5);
    mortarMeshGroup.userData = { productId: "mortar-mu380" };
    scene.add(mortarMeshGroup);
    interactiveMeshes.push(mortarMeshGroup);

    // 8. Zone: Cat & Finishing (Shelves + Paint Cans)
    function createIndustrialRack(x, z) {
      const rackGroup = new THREE.Group();
      const steelMat = new THREE.MeshStandardMaterial({
        color: 0x3b82f6, // Blue metal warehouse racking
        metalness: 0.5,
        roughness: 0.4,
      });

      // Uprights
      [
        [-1.8, -0.6],
        [1.8, -0.6],
        [-1.8, 0.6],
        [1.8, 0.6],
      ].forEach(([rx, rz]) => {
        const post = new THREE.Mesh(new THREE.BoxGeometry(0.12, 4.5, 0.12), steelMat);
        post.position.set(rx, 2.25, rz);
        post.castShadow = true;
        rackGroup.add(post);
      });

      // Horizontal Shelf Beams
      const shelfWoodMat = new THREE.MeshStandardMaterial({
        color: 0xd97706,
        roughness: 0.6,
      });
      [1.0, 2.2, 3.4].forEach((shelfY) => {
        const beam = new THREE.Mesh(new THREE.BoxGeometry(3.8, 0.08, 1.3), shelfWoodMat);
        beam.position.set(0, shelfY, 0);
        beam.castShadow = true;
        beam.receiveShadow = true;
        rackGroup.add(beam);
      });

      rackGroup.position.set(x, 0, z);
      scene.add(rackGroup);
      return rackGroup;
    }

    createIndustrialRack(5.5, 2.5);

    // Dulux Large Paint Pails (Tier 1)
    const duluxTexture = getPaintCanTexture("DULUX CATYLAC", "#e11d48");
    const pailMat = new THREE.MeshStandardMaterial({
      map: duluxTexture,
      metalness: 0.2,
      roughness: 0.4,
    });
    const pailGeo = new THREE.CylinderGeometry(0.32, 0.28, 0.65, 24);

    const duluxGroup = new THREE.Group();
    for (let i = -1.4; i <= 1.4; i += 0.7) {
      const pail = new THREE.Mesh(pailGeo, pailMat);
      pail.position.set(i, 1.35, 0);
      pail.castShadow = true;
      pail.receiveShadow = true;

      // Handle metal loop
      const handle = new THREE.Mesh(
        new THREE.TorusGeometry(0.3, 0.02, 8, 24, Math.PI),
        new THREE.MeshStandardMaterial({ metalness: 0.9, roughness: 0.2 })
      );
      handle.position.set(i, 1.7, 0);
      handle.rotation.x = Math.PI / 6;
      duluxGroup.add(handle);
      duluxGroup.add(pail);
    }
    duluxGroup.position.set(5.5, 0, 2.5);
    duluxGroup.userData = { productId: "cat-dulux" };
    scene.add(duluxGroup);
    interactiveMeshes.push(duluxGroup);

    // No Drop Cans (Tier 2)
    const noDropTexture = getPaintCanTexture("NO DROP ANTI BOCOR", "#0284c7");
    const noDropMat = new THREE.MeshStandardMaterial({
      map: noDropTexture,
      metalness: 0.4,
      roughness: 0.3,
    });
    const canGeo = new THREE.CylinderGeometry(0.22, 0.22, 0.45, 20);

    const noDropGroup = new THREE.Group();
    for (let i = -1.3; i <= 1.3; i += 0.52) {
      const can = new THREE.Mesh(canGeo, noDropMat);
      can.position.set(i, 2.45, 0);
      can.castShadow = true;
      can.receiveShadow = true;
      noDropGroup.add(can);
    }
    noDropGroup.position.set(5.5, 0, 2.5);
    noDropGroup.userData = { productId: "cat-nodrop" };
    scene.add(noDropGroup);
    interactiveMeshes.push(noDropGroup);

    // 9. Zone: Besi Beton & Baja Ringan
    // Cantilever A-Frame Steel Rack
    const besiRackGroup = new THREE.Group();
    const rackSteelMat = new THREE.MeshStandardMaterial({
      color: 0x0284c7,
      metalness: 0.7,
      roughness: 0.3,
    });

    for (let rx = -2; rx <= 2; rx += 2) {
      const post = new THREE.Mesh(new THREE.BoxGeometry(0.2, 4, 0.2), rackSteelMat);
      post.position.set(rx, 2, 0);
      besiRackGroup.add(post);

      // Cantilever arms holding steel
      [1.0, 2.0, 3.0].forEach((armY) => {
        const arm = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.12, 1.2), rackSteelMat);
        arm.position.set(rx, armY, 0.5);
        besiRackGroup.add(arm);
      });
    }

    // Bundles of Rebar Besi Beton (Ribbed metallic cylinders)
    const rebarMat = new THREE.MeshStandardMaterial({
      color: 0x334155,
      metalness: 0.85,
      roughness: 0.3,
    });
    const rebarGeo = new THREE.CylinderGeometry(0.04, 0.04, 5.5, 12);

    const besiGroup = new THREE.Group();
    for (let layer = 0; layer < 3; layer++) {
      for (let c = -0.4; c <= 0.4; c += 0.15) {
        const rod = new THREE.Mesh(rebarGeo, rebarMat);
        rod.rotation.z = Math.PI / 2;
        rod.position.set(0, 1.1 + layer * 0.12, 0.4 + c);
        rod.castShadow = true;
        besiGroup.add(rod);
      }
    }
    besiRackGroup.add(besiGroup);
    besiRackGroup.position.set(-6, 0, -4);
    besiRackGroup.userData = { productId: "besi-10" };
    scene.add(besiRackGroup);
    interactiveMeshes.push(besiRackGroup);

    // Spandek Roof Sheets Stack
    const spandekMat = new THREE.MeshStandardMaterial({
      color: 0x94a3b8,
      metalness: 0.9,
      roughness: 0.2,
    });
    const spandekGroup = new THREE.Group();
    for (let s = 0; s < 12; s++) {
      const sheet = new THREE.Mesh(
        new THREE.BoxGeometry(3.5, 0.02, 1.1),
        spandekMat
      );
      sheet.position.set(0, 0.1 + s * 0.03, 0);
      sheet.castShadow = true;
      spandekGroup.add(sheet);
    }
    spandekGroup.position.set(-6, 0, -1.8);
    spandekGroup.userData = { productId: "spandek-roof" };
    scene.add(spandekGroup);
    interactiveMeshes.push(spandekGroup);

    // 10. Zone: Bata & Pasir
    // Red Clay Bricks (Bata Merah)
    const brickMat = new THREE.MeshStandardMaterial({
      color: 0xb91c1c,
      roughness: 0.9,
    });
    const brickGeo = new THREE.BoxGeometry(0.38, 0.14, 0.2);

    const brickGroup = new THREE.Group();
    for (let layer = 0; layer < 6; layer++) {
      const by = 0.1 + layer * 0.15;
      for (let ix = -0.6; ix <= 0.6; ix += 0.4) {
        for (let iz = -0.5; iz <= 0.5; iz += 0.25) {
          const b = new THREE.Mesh(brickGeo, brickMat);
          b.position.set(ix, by, iz);
          b.castShadow = true;
          brickGroup.add(b);
        }
      }
    }
    brickGroup.position.set(5.5, 0, -5);
    brickGroup.userData = { productId: "bata-merah" };
    scene.add(brickGroup);
    interactiveMeshes.push(brickGroup);

    // Bata Ringan (Hebel)
    const hebelMat = new THREE.MeshStandardMaterial({
      color: 0xf1f5f9,
      roughness: 0.95,
    });
    const hebelGeo = new THREE.BoxGeometry(0.9, 0.35, 0.35);

    const hebelGroup = new THREE.Group();
    for (let layer = 0; layer < 4; layer++) {
      const hy = 0.2 + layer * 0.38;
      for (let c = -0.5; c <= 0.5; c += 0.5) {
        const block = new THREE.Mesh(hebelGeo, hebelMat);
        block.position.set(0, hy, c);
        block.castShadow = true;
        hebelGroup.add(block);
      }
    }
    hebelGroup.position.set(5.5, 0, -2.5);
    hebelGroup.userData = { productId: "bata-hebel" };
    scene.add(hebelGroup);
    interactiveMeshes.push(hebelGroup);

    // Pasir Lumajang Bunker Bay (Concrete partition with sand mound)
    const bunkerWallMat = new THREE.MeshStandardMaterial({
      color: 0x64748b,
      roughness: 0.8,
    });
    const sandBayGroup = new THREE.Group();

    // 3-sided concrete retaining walls
    const bWall1 = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.9, 2.5), bunkerWallMat);
    bWall1.position.set(-1.25, 0.45, 0);
    const bWall2 = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.9, 2.5), bunkerWallMat);
    bWall2.position.set(1.25, 0.45, 0);
    const bWallBack = new THREE.Mesh(new THREE.BoxGeometry(2.5, 0.9, 0.2), bunkerWallMat);
    bWallBack.position.set(0, 0.45, -1.25);
    sandBayGroup.add(bWall1);
    sandBayGroup.add(bWall2);
    sandBayGroup.add(bWallBack);

    // Sand pile (Dark volcanic Lumajang sand)
    const sandMat = new THREE.MeshStandardMaterial({
      color: 0x1e293b,
      roughness: 0.95,
    });
    const sandMound = new THREE.Mesh(
      new THREE.ConeGeometry(1.2, 0.8, 16),
      sandMat
    );
    sandMound.position.set(0, 0.4, 0);
    sandMound.scale.set(1, 1, 1.2);
    sandMound.castShadow = true;
    sandBayGroup.add(sandMound);

    sandBayGroup.position.set(8.8, 0, -4.5);
    sandBayGroup.userData = { productId: "pasir-lumajang" };
    scene.add(sandBayGroup);
    interactiveMeshes.push(sandBayGroup);

    // Wheelbarrow next to sand bay
    const wheelbarrowMat = new THREE.MeshStandardMaterial({
      color: 0xdc2626,
      roughness: 0.5,
    });
    const wbTub = new THREE.Mesh(
      new THREE.CylinderGeometry(0.4, 0.25, 0.35, 4),
      wheelbarrowMat
    );
    wbTub.rotation.y = Math.PI / 4;
    wbTub.position.set(8.8, 0.35, -2.5);
    scene.add(wbTub);

    // 11. Zone: Kasir & POS Counter
    const cashierGroup = new THREE.Group();

    // Wooden desk
    const deskMat = new THREE.MeshStandardMaterial({
      color: 0x78350f,
      roughness: 0.5,
    });
    const desk = new THREE.Mesh(new THREE.BoxGeometry(3.2, 1.1, 1.1), deskMat);
    desk.position.set(0, 0.55, 0);
    desk.castShadow = true;
    cashierGroup.add(desk);

    // Glass privacy screen
    const glassMat = new THREE.MeshPhysicalMaterial({
      color: 0xffffff,
      transparent: true,
      opacity: 0.35,
      roughness: 0.1,
      transmission: 0.9,
    });
    const glass = new THREE.Mesh(new THREE.BoxGeometry(3.0, 0.6, 0.05), glassMat);
    glass.position.set(0, 1.4, 0.45);
    cashierGroup.add(glass);

    // POS Monitor with screen
    const monitorMat = new THREE.MeshStandardMaterial({ color: 0x0f172a });
    const monitorStand = new THREE.Mesh(
      new THREE.CylinderGeometry(0.04, 0.08, 0.2, 12),
      monitorMat
    );
    monitorStand.position.set(0, 1.2, 0);
    cashierGroup.add(monitorStand);

    const monitorScreen = new THREE.Mesh(
      new THREE.BoxGeometry(0.7, 0.45, 0.06),
      new THREE.MeshBasicMaterial({ map: getCashierScreenTexture() })
    );
    monitorScreen.position.set(0, 1.45, 0);
    monitorScreen.rotation.x = -0.15;
    cashierGroup.add(monitorScreen);

    // Barcode scanner
    const scanner = new THREE.Mesh(
      new THREE.CylinderGeometry(0.03, 0.05, 0.25, 8),
      monitorMat
    );
    scanner.position.set(0.6, 1.25, 0.1);
    cashierGroup.add(scanner);

    // Cashier sign
    const kasirSign = new THREE.Mesh(
      new THREE.BoxGeometry(1.6, 0.4, 0.08),
      new THREE.MeshStandardMaterial({
        color: 0xdc2626,
        roughness: 0.3,
      })
    );
    kasirSign.position.set(0, 1.8, 0.45);
    cashierGroup.add(kasirSign);

    cashierGroup.position.set(0, 0, 5.5);
    scene.add(cashierGroup);

    // 12. Delivery Pickup Truck (Daihatsu Gran Max / L300 style)
    const truckGroup = new THREE.Group();
    const truckWhiteMat = new THREE.MeshStandardMaterial({
      color: 0xf8fafc,
      roughness: 0.3,
      metalness: 0.1,
    });
    const truckChassisMat = new THREE.MeshStandardMaterial({
      color: 0x1e293b,
      roughness: 0.7,
    });

    // Cabin
    const cabin = new THREE.Mesh(new THREE.BoxGeometry(1.9, 1.5, 1.8), truckWhiteMat);
    cabin.position.set(0, 1.35, 1.2);
    cabin.castShadow = true;
    truckGroup.add(cabin);

    // Windshield glass
    const windshield = new THREE.Mesh(
      new THREE.BoxGeometry(1.7, 0.75, 0.05),
      new THREE.MeshStandardMaterial({ color: 0x0284c7, roughness: 0.1 })
    );
    windshield.position.set(0, 1.5, 2.12);
    windshield.rotation.x = -0.15;
    truckGroup.add(windshield);

    // Front headlights
    const lightMat = new THREE.MeshBasicMaterial({ color: 0xfef08a });
    const hl1 = new THREE.Mesh(new THREE.BoxGeometry(0.35, 0.2, 0.05), lightMat);
    hl1.position.set(-0.7, 1.0, 2.13);
    const hl2 = new THREE.Mesh(new THREE.BoxGeometry(0.35, 0.2, 0.05), lightMat);
    hl2.position.set(0.7, 1.0, 2.13);
    truckGroup.add(hl1);
    truckGroup.add(hl2);

    // Door Logo "KLAMPIS DEPO"
    const doorLogoMat = new THREE.MeshStandardMaterial({
      map: getTruckDoorTexture(),
      roughness: 0.4,
    });
    const doorLogoLeft = new THREE.Mesh(new THREE.PlaneGeometry(0.75, 0.75), doorLogoMat);
    doorLogoLeft.rotation.y = -Math.PI / 2;
    doorLogoLeft.position.set(-0.96, 1.3, 1.2);
    truckGroup.add(doorLogoLeft);

    const doorLogoRight = new THREE.Mesh(new THREE.PlaneGeometry(0.75, 0.75), doorLogoMat);
    doorLogoRight.rotation.y = Math.PI / 2;
    doorLogoRight.position.set(0.96, 1.3, 1.2);
    truckGroup.add(doorLogoRight);

    // Cargo Bed
    const bed = new THREE.Mesh(new THREE.BoxGeometry(2.0, 0.8, 2.8), truckChassisMat);
    bed.position.set(0, 0.9, -1.0);
    bed.castShadow = true;
    truckGroup.add(bed);

    // Materials loaded in truck bed (Cement bags and pipes)
    for (let i = -0.6; i <= 0.6; i += 0.6) {
      const truckCement = new THREE.Mesh(cementGeo, cementMat);
      truckCement.position.set(i, 1.2, -1.0);
      truckCement.castShadow = true;
      truckGroup.add(truckCement);
    }
    const truckPipes = new THREE.Mesh(
      new THREE.CylinderGeometry(0.12, 0.12, 3.2, 12),
      rebarMat
    );
    truckPipes.rotation.x = Math.PI / 2;
    truckPipes.position.set(0.5, 1.45, -0.9);
    truckGroup.add(truckPipes);

    // 4 Wheels
    const wheelMat = new THREE.MeshStandardMaterial({ color: 0x0f172a, roughness: 0.9 });
    const hubMat = new THREE.MeshStandardMaterial({ color: 0x94a3b8, metalness: 0.8 });
    const wheelGeo = new THREE.CylinderGeometry(0.38, 0.38, 0.28, 16);

    [
      [-1.0, 0.38, 1.2],
      [1.0, 0.38, 1.2],
      [-1.0, 0.38, -1.2],
      [1.0, 0.38, -1.2],
    ].forEach(([wx, wy, wz]) => {
      const wheel = new THREE.Mesh(wheelGeo, wheelMat);
      wheel.rotation.z = Math.PI / 2;
      wheel.position.set(wx, wy, wz);
      wheel.castShadow = true;
      truckGroup.add(wheel);

      const hub = new THREE.Mesh(new THREE.CylinderGeometry(0.18, 0.18, 0.3, 12), hubMat);
      hub.rotation.z = Math.PI / 2;
      hub.position.set(wx, wy, wz);
      truckGroup.add(hub);
    });

    truckGroup.position.set(-10, 0, 7.5);
    truckGroup.rotation.y = -Math.PI / 4;
    scene.add(truckGroup);

    // 13. Animated People / Characters Generator
    function createHumanCharacter({ shirtColor, pantsColor, hasHelmet = false, helmetColor = 0xfacc15 }) {
      const charGroup = new THREE.Group();

      const skinMat = new THREE.MeshStandardMaterial({ color: 0xfbcfe8, roughness: 0.7 });
      const shirtMat = new THREE.MeshStandardMaterial({ color: shirtColor, roughness: 0.6 });
      const pantsMat = new THREE.MeshStandardMaterial({ color: pantsColor, roughness: 0.6 });
      const bootMat = new THREE.MeshStandardMaterial({ color: 0x1e293b, roughness: 0.8 });

      // Torso
      const torso = new THREE.Mesh(new THREE.BoxGeometry(0.42, 0.55, 0.25), shirtMat);
      torso.position.y = 1.05;
      torso.castShadow = true;
      charGroup.add(torso);

      // Head
      const head = new THREE.Mesh(new THREE.SphereGeometry(0.16, 16, 16), skinMat);
      head.position.y = 1.48;
      head.castShadow = true;
      charGroup.add(head);

      // Hard Hat / Helmet
      if (hasHelmet) {
        const helmet = new THREE.Mesh(
          new THREE.SphereGeometry(0.19, 16, 16, 0, Math.PI * 2, 0, Math.PI / 2),
          new THREE.MeshStandardMaterial({ color: helmetColor, roughness: 0.3 })
        );
        helmet.position.y = 1.52;
        charGroup.add(helmet);

        const brim = new THREE.Mesh(
          new THREE.CylinderGeometry(0.24, 0.24, 0.03, 16),
          new THREE.MeshStandardMaterial({ color: helmetColor })
        );
        brim.position.y = 1.48;
        charGroup.add(brim);
      }

      // Arms
      const armGeo = new THREE.BoxGeometry(0.12, 0.45, 0.12);
      const leftArm = new THREE.Mesh(armGeo, shirtMat);
      leftArm.position.set(-0.28, 1.05, 0);
      charGroup.add(leftArm);

      const rightArm = new THREE.Mesh(armGeo, shirtMat);
      rightArm.position.set(0.28, 1.05, 0);
      charGroup.add(rightArm);

      // Legs
      const legGeo = new THREE.BoxGeometry(0.15, 0.65, 0.15);
      const leftLeg = new THREE.Mesh(legGeo, pantsMat);
      leftLeg.position.set(-0.12, 0.45, 0);
      leftLeg.castShadow = true;
      charGroup.add(leftLeg);

      const rightLeg = new THREE.Mesh(legGeo, pantsMat);
      rightLeg.position.set(0.12, 0.45, 0);
      rightLeg.castShadow = true;
      charGroup.add(rightLeg);

      // Boots
      const leftBoot = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.14, 0.22), bootMat);
      leftBoot.position.set(-0.12, 0.07, 0.03);
      charGroup.add(leftBoot);

      const rightBoot = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.14, 0.22), bootMat);
      rightBoot.position.set(0.12, 0.07, 0.03);
      charGroup.add(rightBoot);

      return {
        group: charGroup,
        leftLeg,
        rightLeg,
        leftArm,
        rightArm,
      };
    }

    // Customer 1: Pak Budi (Kontraktor) with Flatbed Cart
    const customer1 = createHumanCharacter({
      shirtColor: 0xea580c, // Safety Orange
      pantsColor: 0x1e3a8a, // Blue Jeans
      hasHelmet: true,
      helmetColor: 0xfacc15, // Yellow Contractor Helmet
    });

    // Flatbed Trolley / Cart pushed by Pak Budi
    const trolleyGroup = new THREE.Group();
    const trolleyPlatform = new THREE.Mesh(
      new THREE.BoxGeometry(1.4, 0.08, 0.9),
      new THREE.MeshStandardMaterial({ color: 0x334155, roughness: 0.6 })
    );
    trolleyPlatform.position.set(0, 0.2, 0.8);
    trolleyGroup.add(trolleyPlatform);

    const handleBar = new THREE.Mesh(
      new THREE.BoxGeometry(0.08, 0.85, 0.85),
      new THREE.MeshStandardMaterial({ color: 0xdc2626 })
    );
    handleBar.position.set(0, 0.6, 0.35);
    trolleyGroup.add(handleBar);

    // Cement sack loaded on trolley
    const cartCement = new THREE.Mesh(cementGeo, cementMat);
    cartCement.position.set(0, 0.35, 0.8);
    cartCement.visible = false;
    trolleyGroup.add(cartCement);

    customer1.group.add(trolleyGroup);
    scene.add(customer1.group);

    // Customer 2: Ibu Rina (Pelanggan Cat)
    const customer2 = createHumanCharacter({
      shirtColor: 0xec4899, // Pink blouse
      pantsColor: 0x334155,
      hasHelmet: false,
    });
    scene.add(customer2.group);

    // Staff 1: Mas Joko (Staff Gudang Klampis Depo)
    const staff1 = createHumanCharacter({
      shirtColor: 0x1d4ed8, // Blue uniform
      pantsColor: 0x1e293b,
      hasHelmet: true,
      helmetColor: 0xffffff,
    });
    scene.add(staff1.group);

    // Cashier: Mbak Siti (Kasir behind counter)
    const cashierPerson = createHumanCharacter({
      shirtColor: 0xdc2626, // Red Klampis Depo polo
      pantsColor: 0x1e293b,
      hasHelmet: false,
    });
    cashierPerson.group.position.set(0, 0, 4.8);
    cashierPerson.group.rotation.y = 0;
    scene.add(cashierPerson.group);

    // 14. Animation State Machine for Characters & Dynamic Speech Bubbles
    let simTime = 0;

    // Pak Budi Path Waypoints
    const c1Waypoints = [
      { x: 0, z: 14, text: "Bismillah, belanja semen & besi di Klampis Depo.", hasBag: false, wait: 2 },
      { x: -5, z: 3, text: "Semen Gresik 40kg ready banyak, muat 10 sak ke troli!", hasBag: true, wait: 4 },
      { x: 0, z: 6.8, text: "Mbak Siti, bayar Semen Gresik 10 sak ya!", hasBag: true, wait: 4 },
      { x: -8.5, z: 7.5, text: "Mas Joko, tolong oper ke pick-up Klampis Depo ya!", hasBag: false, wait: 3 },
    ];
    let c1LegIndex = 0;
    let c1Progress = 0;
    let c1WaitTimer = 0;

    // Ibu Rina Path Waypoints
    const c2Waypoints = [
      { x: 4.5, z: 12, text: "Cari cat tembok Dulux putih untuk renovasi ruang tamu.", wait: 2 },
      { x: 4.5, z: 3, text: "Dulux Catylac interior ready stock, ambil 1 pail.", wait: 4 },
      { x: 1.2, z: 6.8, text: "Mbak kasir, catylac putihnya sekalian minta nota ya.", wait: 4 },
      { x: 4.5, z: 12, text: "Alhamdulillah selesai, belanja di Klampis Depo cepat & murah!", wait: 3 },
    ];
    let c2LegIndex = 0;
    let c2Progress = 0;
    let c2WaitTimer = 0;

    // Staff Joko Path Waypoints
    const s1Waypoints = [
      { x: -6, z: 3.5, text: "Bantu angkut material pelanggan ke kendaraan...", wait: 2 },
      { x: -8.5, z: 6.5, text: "Muat semen ke bak pick-up pengiriman Klampis Depo.", wait: 4 },
    ];
    let s1LegIndex = 0;
    let s1Progress = 0;
    let s1WaitTimer = 0;

    // 15. Camera Preset Tweening Function
    stateRef.current.cameraMoveFunc = (zone) => {
      if (!zone || !zone.cameraPos) return;
      stateRef.current.targetCameraPos = new THREE.Vector3(...zone.cameraPos);
      stateRef.current.targetLookAt = new THREE.Vector3(...zone.target);
    };

    // 16. Raycaster for Interactive 3D Product Clicks
    const raycaster = new THREE.Raycaster();
    const mouse = new THREE.Vector2();

    const getIntersectedProduct = (event) => {
      const rect = renderer.domElement.getBoundingClientRect();
      mouse.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
      mouse.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;
      raycaster.setFromCamera(mouse, camera);

      const intersects = raycaster.intersectObjects(scene.children, true);
      for (let hit of intersects) {
        let cur = hit.object;
        while (cur && cur !== scene) {
          if (cur.userData && cur.userData.productId) {
            return { product: cur.userData.productId, point: hit.point };
          }
          cur = cur.parent;
        }
      }
      return null;
    };

    const handlePointerMove = (e) => {
      const hit = getIntersectedProduct(e);
      if (hit) {
        container.style.cursor = "pointer";
        if (onHoverItem) onHoverItem(hit.product);
      } else {
        container.style.cursor = "grab";
        if (onHoverItem) onHoverItem(null);
      }
    };

    const handleClick = (e) => {
      const hit = getIntersectedProduct(e);
      if (hit) {
        soundFX.playItemSelect();
        if (onSelectItem) onSelectItem(hit.product);
      }
    };

    renderer.domElement.addEventListener("pointermove", handlePointerMove);
    renderer.domElement.addEventListener("click", handleClick);

    // 17. Animation & Render Loop
    let animId;
    let lastTime = performance.now();

    const animate = () => {
      animId = requestAnimationFrame(animate);

      const now = performance.now();
      const delta = Math.min((now - lastTime) / 1000, 0.1);
      lastTime = now;
      const speed = stateRef.current.simSpeed || 1;
      simTime += delta * speed;

      // Smooth Camera Tweening
      if (stateRef.current.targetCameraPos) {
        camera.position.lerp(stateRef.current.targetCameraPos, 0.05);
        controls.target.lerp(stateRef.current.targetLookAt, 0.05);
        if (camera.position.distanceTo(stateRef.current.targetCameraPos) < 0.1) {
          stateRef.current.targetCameraPos = null;
        }
      }

      controls.update();

      // --- Character 1: Pak Budi Navigation ---
      const curW1 = c1Waypoints[c1LegIndex];
      const nextW1 = c1Waypoints[(c1LegIndex + 1) % c1Waypoints.length];

      if (c1WaitTimer > 0) {
        c1WaitTimer -= delta * speed;
        // Idle breathing
        customer1.leftLeg.rotation.x = 0;
        customer1.rightLeg.rotation.x = 0;
      } else {
        const dx = nextW1.x - curW1.x;
        const dz = nextW1.z - curW1.z;
        const dist = Math.hypot(dx, dz);
        const moveStep = (2.2 * delta * speed) / dist;

        c1Progress += moveStep;
        if (c1Progress >= 1) {
          c1Progress = 0;
          c1LegIndex = (c1LegIndex + 1) % c1Waypoints.length;
          c1WaitTimer = nextW1.wait || 2;
          cartCement.visible = nextW1.hasBag;

          // Play cash register when at cashier
          if (nextW1.x === 0 && nextW1.z === 6.8) {
            soundFX.playCashRegister();
          }
        } else {
          const posX = curW1.x + dx * c1Progress;
          const posZ = curW1.z + dz * c1Progress;
          customer1.group.position.set(posX, 0, posZ);

          const angle = Math.atan2(dx, dz);
          customer1.group.rotation.y = angle;

          // Walking limb swing
          const walkCycle = Math.sin(simTime * 8);
          customer1.leftLeg.rotation.x = walkCycle * 0.6;
          customer1.rightLeg.rotation.x = -walkCycle * 0.6;
          customer1.leftArm.rotation.x = -walkCycle * 0.4;
          customer1.rightArm.rotation.x = walkCycle * 0.4;
        }
      }

      // --- Character 2: Ibu Rina Navigation ---
      const curW2 = c2Waypoints[c2LegIndex];
      const nextW2 = c2Waypoints[(c2LegIndex + 1) % c2Waypoints.length];

      if (c2WaitTimer > 0) {
        c2WaitTimer -= delta * speed;
        customer2.leftLeg.rotation.x = 0;
        customer2.rightLeg.rotation.x = 0;
      } else {
        const dx = nextW2.x - curW2.x;
        const dz = nextW2.z - curW2.z;
        const dist = Math.hypot(dx, dz);
        const moveStep = (1.8 * delta * speed) / dist;

        c2Progress += moveStep;
        if (c2Progress >= 1) {
          c2Progress = 0;
          c2LegIndex = (c2LegIndex + 1) % c2Waypoints.length;
          c2WaitTimer = nextW2.wait || 3;
        } else {
          const posX = curW2.x + dx * c2Progress;
          const posZ = curW2.z + dz * c2Progress;
          customer2.group.position.set(posX, 0, posZ);
          customer2.group.rotation.y = Math.atan2(dx, dz);

          const walkCycle = Math.sin(simTime * 7);
          customer2.leftLeg.rotation.x = walkCycle * 0.5;
          customer2.rightLeg.rotation.x = -walkCycle * 0.5;
          customer2.leftArm.rotation.x = -walkCycle * 0.3;
          customer2.rightArm.rotation.x = walkCycle * 0.3;
        }
      }

      // --- Character 3: Mas Joko (Staff) ---
      const curS1 = s1Waypoints[s1LegIndex];
      const nextS1 = s1Waypoints[(s1LegIndex + 1) % s1Waypoints.length];

      if (s1WaitTimer > 0) {
        s1WaitTimer -= delta * speed;
        staff1.leftLeg.rotation.x = 0;
        staff1.rightLeg.rotation.x = 0;
      } else {
        const dx = nextS1.x - curS1.x;
        const dz = nextS1.z - curS1.z;
        const dist = Math.hypot(dx, dz);
        const moveStep = (2.0 * delta * speed) / dist;

        s1Progress += moveStep;
        if (s1Progress >= 1) {
          s1Progress = 0;
          s1LegIndex = (s1LegIndex + 1) % s1Waypoints.length;
          s1WaitTimer = nextS1.wait || 2;
        } else {
          const posX = curS1.x + dx * s1Progress;
          const posZ = curS1.z + dz * s1Progress;
          staff1.group.position.set(posX, 0, posZ);
          staff1.group.rotation.y = Math.atan2(dx, dz);

          const walkCycle = Math.sin(simTime * 8);
          staff1.leftLeg.rotation.x = walkCycle * 0.6;
          staff1.rightLeg.rotation.x = -walkCycle * 0.6;
        }
      }

      // Cashier arm typing animation
      cashierPerson.leftArm.rotation.x = -0.6 + Math.sin(simTime * 3) * 0.15;
      cashierPerson.rightArm.rotation.x = -0.6 + Math.cos(simTime * 3.5) * 0.15;

      // 18. Project 3D Screen Coordinates for Character Speech Bubbles
      if (onUpdateBubbles) {
        const bubbles = [];

        function project3DToScreen(pos3D) {
          const temp = pos3D.clone();
          temp.project(camera);
          const x = ((temp.x + 1) * width) / 2;
          const y = ((-temp.y + 1) * height) / 2;
          const isVisible = temp.z < 1;
          return { x, y, isVisible };
        }

        // Pak Budi bubble
        const p1 = customer1.group.position.clone().add(new THREE.Vector3(0, 1.85, 0));
        const s1 = project3DToScreen(p1);
        if (s1.isVisible) {
          bubbles.push({
            id: "budi",
            name: "Pak Budi (Kontraktor)",
            role: "Pelanggan Proyek",
            avatar: "👷",
            text: curW1.text,
            screenX: s1.x,
            screenY: s1.y,
          });
        }

        // Ibu Rina bubble
        const p2 = customer2.group.position.clone().add(new THREE.Vector3(0, 1.85, 0));
        const s2 = project3DToScreen(p2);
        if (s2.isVisible) {
          bubbles.push({
            id: "rina",
            name: "Ibu Rina",
            role: "Pemilik Rumah",
            avatar: "👩",
            text: curW2.text,
            screenX: s2.x,
            screenY: s2.y,
          });
        }

        // Mas Joko bubble
        const p3 = staff1.group.position.clone().add(new THREE.Vector3(0, 1.85, 0));
        const s3 = project3DToScreen(p3);
        if (s3.isVisible) {
          bubbles.push({
            id: "joko",
            name: "Mas Joko",
            role: "Staf Gudang Depo",
            avatar: "🚛",
            text: curS1.text,
            screenX: s3.x,
            screenY: s3.y,
          });
        }

        onUpdateBubbles(bubbles);
      }

      renderer.render(scene, camera);
    };

    animate();

    // 19. Resize Handler
    const handleResize = () => {
      if (!container) return;
      const w = container.clientWidth;
      const h = container.clientHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
    };

    window.addEventListener("resize", handleResize);

    return () => {
      cancelAnimationFrame(animId);
      window.removeEventListener("resize", handleResize);
      renderer.domElement.removeEventListener("pointermove", handlePointerMove);
      renderer.domElement.removeEventListener("click", handleClick);
      renderer.dispose();
      if (container.contains(renderer.domElement)) {
        container.removeChild(renderer.domElement);
      }
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [isNight]);

  return <div ref={mountRef} className={`w-full h-full relative ${className}`} />;
}
